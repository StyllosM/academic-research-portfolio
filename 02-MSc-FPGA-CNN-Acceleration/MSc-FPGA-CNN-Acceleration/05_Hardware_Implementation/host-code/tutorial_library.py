import os
from pathlib import Path

import numpy as np
import serial
import onnx
from onnx import defs
import onnxruntime as ort


# ---------------------------------------------------------------------------
# Paths
# ---------------------------------------------------------------------------

BASE_DIR = Path(__file__).resolve().parent
MODELS_DIR = BASE_DIR / "MODELS"

# Default ONNX model path for the MobileNetV2 x0.5 classifier
MOBILENET_ONNX_PATH = str(MODELS_DIR / "mobilenetv2_x0_5.onnx")


# ---------------------------------------------------------------------------
# MNIST helpers
# ---------------------------------------------------------------------------

def get_MNIST_image(idx: int) -> np.ndarray:
    """Return one MNIST test image, normalised to [-1, 1].

    The dataset files t10k-images-idx3-ubyte and t10k-labels-idx1-ubyte are
    expected to be inside the MODELS/ directory next to this script.
    """
    image_path = MODELS_DIR / "t10k-images-idx3-ubyte"

    # Read raw bytes from the IDX file (16-byte header, then 28*28 bytes per img)
    with open(image_path, "rb") as fh:
        fh.seek(16 + idx * 28 * 28)
        arr = fh.read(28 * 28)

    arr = np.frombuffer(arr, dtype=np.uint8).astype("float32")

    # Normalise to [-1, 1] like in the tutorial
    arr = arr - (np.max(arr) + np.min(arr)) / 2.0
    max_abs = np.max(np.abs(arr))
    if max_abs > 0:
        arr = arr / max_abs

    # Reshape to NCHW = (1, 1, 28, 28)
    arr = arr.reshape(1, 1, 28, 28)

    return arr


def get_MNIST_label(idx: int) -> int:
    """Return the label (0-9) of the idx-th MNIST test image."""
    label_path = MODELS_DIR / "t10k-labels-idx1-ubyte"

    with open(label_path, "rb") as fh:
        # 8-byte header for labels
        fh.seek(8 + idx)
        label_byte = fh.read(1)

    return int.from_bytes(label_byte, byteorder="big")


# ---------------------------------------------------------------------------
# Input adaptation for MobileNetV2
# ---------------------------------------------------------------------------

def prepare_mobilenet_input(mnist_img: np.ndarray) -> np.ndarray:
    """
    Adapt a MNIST image (1x1x28x28) to the MobileNetV2 1x3x32x32 input:

    - Ensure NCHW layout
    - Replicate channel 1 -> 3
    - Zero-pad from 28x28 to 32x32, centered
    """
    arr = np.asarray(mnist_img, dtype=np.float32)

    # Ensure 4D NCHW
    if arr.ndim == 2:          # H,W
        arr = arr[np.newaxis, np.newaxis, :, :]
    elif arr.ndim == 3:        # C,H,W or H,W,C
        if arr.shape[0] in (1, 3):
            arr = arr[np.newaxis, ...]
        else:  # H,W,C
            arr = np.transpose(arr, (2, 0, 1))[np.newaxis, ...]
    elif arr.ndim != 4:
        raise ValueError(f"Unsupported MNIST shape {arr.shape}")

    n, c, h, w = arr.shape

    # 1) Channels: 1 -> 3 (grayscale to RGB-like)
    if c == 1:
        arr = np.repeat(arr, 3, axis=1)
        c = 3
    elif c != 3:
        raise ValueError(f"Expected 1 or 3 channels, got {c}")

    # 2) Spatial: pad 28x28 -> 32x32 (center)
    target_h, target_w = 32, 32
    if (h, w) != (target_h, target_w):
        if h <= target_h and w <= target_w:
            padded = np.zeros((n, c, target_h, target_w), dtype=np.float32)
            top = (target_h - h) // 2
            left = (target_w - w) // 2
            padded[:, :, top:top + h, left:left + w] = arr
            arr = padded
        else:
            raise ValueError(
                f"Cannot shrink spatial dims from {(h, w)} to {(target_h, target_w)}"
            )

    return arr


# ---------------------------------------------------------------------------
# UART helpers (PC <-> Zynq)
# ---------------------------------------------------------------------------

def send_array(serial_descriptor, array: np.ndarray) -> None:
    """Send a numpy array over UART as space-separated integers.

    The array is first flattened and scaled to a simple fixed-point
    representation (×256) matching the C++ side of the tutorial.

    serial_descriptor can be either:
      - a string like "/dev/ttyACM0"  -> open/close inside this function
      - an already-open pySerial object -> use it directly (no close)
    """
    # Flatten and convert to 16-bit integers with scaling
    flat = np.asarray(array, dtype=np.float32).reshape(-1)
    flat = (flat * 256.0).astype(np.int16)

    # Build "v0 v1 v2 ...\n"
    payload = " ".join(str(int(v)) for v in flat) + "\n"
    payload_bytes = payload.encode("ascii")

    # Decide if we own the serial port or it was passed in
    if hasattr(serial_descriptor, "write"):
        # Assume this is an already-open Serial object
        ser = serial_descriptor
        ser.write(payload_bytes)
        ser.flush()
    else:
        # serial_descriptor is a port name string: open temporarily
        with serial.Serial(
            port=serial_descriptor,
            baudrate=115200,
            bytesize=8,
            parity="N",
            stopbits=1,
            timeout=None,
            xonxoff=False,
            rtscts=False,
        ) as ser:
            ser.write(payload_bytes)
            ser.flush()


def receive_array(serial_descriptor, output_classes: int, timeout: float = 5.0) -> np.ndarray:
    """Receive a 1D array of logits from the FPGA over UART.

    Debug version:
    - Works with a port name *or* an already-open Serial object
    - Uses an overall timeout (in seconds)
    - Prints raw text from the board
    - Interprets the received 16-bit words as *signed* fixed-point
      with scale 1/256.
    """
    import time
    import re

    # Decide if we own the serial port
    owner = False
    if hasattr(serial_descriptor, "read"):
        ser = serial_descriptor           # already-open Serial
    else:
        ser = serial.Serial(
            port=serial_descriptor,
            baudrate=115200,
            bytesize=8,
            parity="N",
            stopbits=1,
            timeout=0.1,   # short per-read timeout; overall handled ourselves
            xonxoff=False,
            rtscts=False,
        )
        owner = True

    try:
        # Make sure per-read timeout is small so our loop can enforce `timeout`
        try:
            ser.timeout = 0.1
        except Exception:
            pass

        print(f"[DEBUG] Waiting for FPGA output (overall timeout={timeout}s)...")

        buffer = b""
        start = time.time()

        while True:
            chunk = ser.read(1024)
            if chunk:
                buffer += chunk
                print(f"[DEBUG] Got chunk: {chunk!r}")
                # Break early if we see a newline (we usually get both lines at once)
                if b"\n" in buffer:
                    break

            if time.time() - start > timeout:
                print("[DEBUG] Overall timeout reached while waiting for FPGA output.")
                break

        if not buffer:
            print("[DEBUG] No data received from FPGA.")
            return np.array([], dtype=np.float32)

        # Decode whatever we got
        text = buffer.decode("ascii", errors="replace")
        print(f"[DEBUG] Full text from FPGA: {text!r}")

        # Extract integers from the text
        nums = re.findall(r"-?\d+", text)
        if len(nums) < output_classes:
            print(f"[DEBUG] Warning: expected {output_classes} values, found {len(nums)}")

        nums = nums[:output_classes]
        values = [int(n) for n in nums]

        # Interpret as signed int16 fixed-point (scale 1/256)
        raw_u16 = np.array(values, dtype=np.uint16)
        raw_i16 = raw_u16.view(np.int16)
        flat_fpgaoutput = raw_i16.astype(np.float32) / 256.0

        print(f"[DEBUG] Raw int16 logits: {raw_i16}")
        print(f"[DEBUG] Scaled logits: {flat_fpgaoutput}")

        return flat_fpgaoutput

    finally:
        if owner:
            ser.close()


def receive_string(serial_descriptor: str) -> str:
    """Receive a single line from the FPGA as a UTF-8 string."""
    with serial.Serial(
        port=serial_descriptor,
        baudrate=115200,
        bytesize=8,
        parity="N",
        stopbits=1,
        timeout=None,
        xonxoff=False,
        rtscts=False,
    ) as ser:
        return ser.readline().decode("ascii")


# ---------------------------------------------------------------------------
# ONNX Runtime helper (reference CPU inference)
# ---------------------------------------------------------------------------

def _sanitize_onnx_model_for_ort(model_path: str) -> onnx.ModelProto:
    """Load an ONNX model and drop any non-standard attributes.

    fpgaConvNet annotates models with extra attributes like `weight_width`
    that are not part of the official ONNX operator schemas. onnxruntime
    treats those as an error, so here we look up the schema for each
    operator and keep only the attributes that belong to that schema.
    """
    model = onnx.load(model_path)

    # Map domain -> opset version ("" is the default ONNX domain)
    opset_imports = {imp.domain: imp.version for imp in model.opset_import}
    default_version = opset_imports.get("", next(iter(opset_imports.values()), 13))

    schema_cache = {}

    for node in model.graph.node:
        domain = node.domain or ""
        version = opset_imports.get(domain, default_version)
        key = (domain, node.op_type)

        if key not in schema_cache:
            try:
                schema = defs.get_schema(node.op_type, version, domain)
                allowed = set(schema.attributes.keys())
            except Exception:
                # Custom op or unknown schema – don't touch its attributes
                allowed = None
            schema_cache[key] = allowed

        allowed = schema_cache[key]
        if allowed is None:
            continue

        # Keep only attributes declared in the official schema
        keep = [a for a in node.attribute if a.name in allowed]
        del node.attribute[:]
        node.attribute.extend(keep)

    return model


def run_inference(model_path: str, img: np.ndarray) -> np.ndarray:
    """
    Run ONNX model on CPU.

    - Loads and sanitizes the ONNX (removes non-standard attributes like
      weight_width, acc_width, block_floating_point, etc.)
    - Adapts MNIST 1x28x28 input to the model's expected shape (e.g. 3x32x32)
    """
    # 1. Sanitize model and create ORT session
    model = _sanitize_onnx_model_for_ort(model_path)
    model_bytes = model.SerializeToString()
    sess = ort.InferenceSession(model_bytes, providers=["CPUExecutionProvider"])

    # 2. Prepare input tensor (we already adapted MNIST to 1x3x32x32)
    input_meta = sess.get_inputs()[0]
    input_name = input_meta.name
    input_shape = input_meta.shape  # e.g. [1, 3, 32, 32] or [None, 3, 32, 32]

    arr = np.asarray(img, dtype=np.float32)

    # Ensure 4D NCHW
    if arr.ndim == 2:          # H, W
        arr = arr[np.newaxis, np.newaxis, :, :]
    elif arr.ndim == 3:        # C,H,W or H,W,C
        if arr.shape[0] in (1, 3):
            arr = arr[np.newaxis, ...]
        else:
            # Assume H,W,C -> C,H,W
            arr = np.transpose(arr, (2, 0, 1))[np.newaxis, ...]
    elif arr.ndim != 4:
        raise ValueError(f"Unsupported input shape {arr.shape} for run_inference()")

    n, c, h, w = arr.shape

    # Turn symbolic dims into concrete ints (or None)
    exp_dims = []
    for d in input_shape:
        if isinstance(d, str) or d is None:
            exp_dims.append(None)
        else:
            exp_dims.append(int(d))

    # Fix channels if needed (e.g. 1 -> 3)
    if len(exp_dims) >= 2 and exp_dims[1] is not None and c != exp_dims[1]:
        if c == 1 and exp_dims[1] == 3:
            arr = np.repeat(arr, 3, axis=1)
            c = 3
        else:
            raise ValueError(
                f"Cannot adapt channels from {c} to expected {exp_dims[1]}"
            )

    # Fix spatial size by zero-padding if needed (e.g. 28 -> 32)
    if len(exp_dims) >= 4 and exp_dims[2] is not None and exp_dims[3] is not None:
        target_h, target_w = exp_dims[2], exp_dims[3]
        if (h, w) != (target_h, target_w):
            if h <= target_h and w <= target_w:
                padded = np.zeros((n, c, target_h, target_w), dtype=np.float32)
                top = (target_h - h) // 2
                left = (target_w - w) // 2
                padded[:, :, top:top + h, left:left + w] = arr
                arr = padded
            else:
                raise ValueError(
                    f"Cannot shrink spatial dims from {(h, w)} to expected {(target_h, target_w)}"
                )

    # 3. Run inference
    outputs = sess.run(None, {input_name: arr})
    return outputs[0]

