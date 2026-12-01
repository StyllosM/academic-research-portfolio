import sys
import numpy as np
import serial

import tutorial_library as tl


def main():
    if len(sys.argv) != 3:
        print("Usage: python3 main.py <serial_port> <mnist_index>")
        sys.exit(1)

    port = sys.argv[1]
    idx = int(sys.argv[2])

    print(f"The index is: {idx}")

    # ------------------------------------------------------------------
    # 1) Load MNIST image + label
    # ------------------------------------------------------------------
    img_mnist = tl.get_MNIST_image(idx)
    label = tl.get_MNIST_label(idx)
    print(f"MNIST label: {label}")

    # Adapt MNIST 1x1x28x28 -> MobileNetV2 1x3x32x32
    img_hw = tl.prepare_mobilenet_input(img_mnist)
    print(f"Hardware input shape: {img_hw.shape}, total elements: {img_hw.size}")

    # ------------------------------------------------------------------
    # 2) Run reference ONNX model on CPU
    # ------------------------------------------------------------------
    print("Running ONNX reference inference...")
    ref_logits = tl.run_inference(tl.MOBILENET_ONNX_PATH, img_hw)
    ref_logits_flat = ref_logits.flatten()
    print("Reference logits:", ref_logits_flat)
    ref_pred = int(np.argmax(ref_logits_flat))
    print("Reference prediction:", ref_pred)

    # ------------------------------------------------------------------
    # 3) Open UART once and keep it open for the whole transaction
    # ------------------------------------------------------------------
    with serial.Serial(
        port=port,
        baudrate=115200,
        bytesize=8,
        parity="N",
        stopbits=1,
        timeout=None,
        xonxoff=False,
        rtscts=False,
    ) as ser:
        # --------------------------------------------------------------
        # 3a) Send input tensor as fixed-point over UART
        # --------------------------------------------------------------
        print("Sending image to FPGA over UART...")
        tl.send_array(ser, img_hw)

        # --------------------------------------------------------------
        # 3b) Receive 10 output logits from FPGA
        # --------------------------------------------------------------
        print("Waiting for FPGA output...")
        fpga_output = tl.receive_array(ser, output_classes=10, timeout=5.0)

    if fpga_output.size == 0:
        print("ERROR: No data received from FPGA – cannot compute prediction.")
        return

    print(f"Flat FPGA readout ({len(fpga_output)} items): {fpga_output}")

    # ------------------------------------------------------------------
    # 4) Compare predictions
    # ------------------------------------------------------------------
    fpga_pred = int(np.argmax(fpga_output))
    print(f"FPGA prediction: {fpga_pred}\n")
    print("Comparison:")
    print(f"Reference prediction: {ref_pred}, FPGA prediction: {fpga_pred}")


if __name__ == "__main__":
    main()

