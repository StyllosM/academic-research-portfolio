# ZedBoard hardware/software interface experiments

Historical MSc thesis artifacts (December 2025). This is an evidence collection, **not a standalone buildable project or a validated classifier**. Do not execute the historical embedded application unchanged: the output buffer size and layout do not match the generated accelerator interface.

## Contents

- `host-code/`: original modified Python host scripts and upstream MNIST download helper. The host expects `MODELS/mobilenetv2_x0_5.onnx`, `MODELS/t10k-images-idx3-ubyte` and `MODELS/t10k-labels-idx1-ubyte`. Model and dataset files are omitted; recover from the local archive or original sources subject to redistribution permission. The historical download helper may require updated URLs.
- `ps-code/`: original standalone modified embedded C++ source.
- `diffs/`: textual comparisons against the supplied upstream tutorial snapshot (`16bc7987878d79c5705b2c813f6c426e46112be6`). This is the comparison baseline, not a verified historical checkout.
- `Vivado_Project_Evidence/`: selected project metadata, block design, exported Tcl, placed utilisation, routed timing and routing reports, and the SDK copy of `main.cc` (which uses `std::endl` to flush the UART output). Generated project files are evidence, not original hand-written code. The complete generated IP, dependencies and build tree are not included.
- `HLS_Interface_Evidence/`: archived Greedy Partition configuration and generated partition-0 interface header. Generated material is retained to explain the interface mismatch.

## Attribution

Based on the fpgaConvNet introductory hardware tutorial: https://github.com/AlexMontgomerie/fpgaconvnet-tutorial/tree/16bc7987878d79c5705b2c813f6c426e46112be6/tutorial/1_simple_end_to_end . The supplied upstream MIT licence is retained in `UPSTREAM_LICENSE.txt`. Other generated/tool files and third-party material may have separate terms; check permission before public redistribution.

## Evidence and limitations

The Vivado project targets Digilent ZedBoard (xc7z020clg484-1). The routed report lists a 125 MHz clock, +0.649 ns setup slack, +0.023 ns hold slack, and the route report lists zero routing errors. The source project contains a bitstream (not redistributed in this selection).

The archived HLS partition-0 top-level Verilog and Vivado IP top-level Verilog have the same SHA-256 digest:

`e6fadb0fef892c552f640fa36bf369d3628a776e4894636c7414a75488716e99`

The HLS configuration identifies partition 0 as Conv_0 only, and the generated header defines a 32 x 32 x 1 output per weight configuration with a weight reloading factor of 16. The historical C++ application assumes ten outputs and allocates only three 64-bit words. Its packing and buffer sizing do not match the generated one-stream feature-map interface. It also does not schedule all weight reloads and all network partitions. The recorded 224 microsecond result therefore must not be presented as complete-network classification latency. Numerical classification was not validated by the archived run. The buffer mismatch may cause out-of-bounds device writes; it is not a proven diagnosis of every observed numerical error.

The original `single_layer_tutorial.zip` has no readable central directory in the supplied archive and could not be fully inspected. The standalone baseline C++ source is identical to upstream and omitted. Original archival sources have not been edited. This selection has not been built or executed. Before public upload, review reports and project metadata for local paths/hostnames and any redistribution restrictions.
