# HLS experiment evidence

Selected historical artifacts from two MSc thesis experiments using Vivado HLS 2019.1.
This collection is for inspection and traceability, not a standalone runnable HLS project.
Original file contents and paths within each experiment are retained.

- `reports/sa` and `reports/gp`: analytical optimiser configuration and report.
- `partition_0/solution/syn/report`: top-level HLS synthesis estimate.
- `partition_0/solution/csim/report`: C simulation log.
- `partition_0/solution/sim/report`: RTL co-simulation summary.
- `vivado_hls.log`: original combined tool log.
- `8_All_In_One_ONNX.ipynb`: archived experiment notebook.

Only partition 0 has actual build files in each original archive; other partition folders are empty.
MobileNetV2 x0.5: testbench prints FAILED in C simulation and RTL post-checking despite tool-level success messages.
VGG16-BN: testbench prints PASSED in both stages, but the HLS synthesis LUT estimate exceeds device capacity.
Both are partial experiments, not complete network hardware validation.
The reports record the ZC702 board identifier even though the notebook selects zedboard.toml.
Local filesystem paths may appear in original artifacts; review before publishing.
Generated code, IP packages, weights, data, caches and simulation intermediates are omitted.
