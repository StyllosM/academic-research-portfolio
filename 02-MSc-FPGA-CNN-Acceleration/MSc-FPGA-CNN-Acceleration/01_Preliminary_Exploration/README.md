# Preliminary FPGA deployment exploration

Research context from the December 2025 MSc thesis, *Accelerating Deep Neural Networks with FPGAs*, and historical research notes (Status.pdf). This section is a retrospective summary, not a recovered executable project.

## KCU105: Vivado and Vitis HLS

- Initial board setup and a push-button/LED experiment were reported to work.
- Image loading was explored; HDMI display integration was not resolved.
- An early MNIST-style CNN design and C++/HLS approaches were investigated.
- Licensing, tool setup, board integration and the effort required for custom hardware interfaces limited progress toward more complex CNN deployment.

## Kria KV260: Vitis AI

- Explored host and board setup, Linux environments, Docker, the Vitis AI PyTorch workflow and ONNX Runtime integration.
- A supplied PyTorch example was reported to run successfully. Attempts to deploy a custom CNN encountered compiler/dependency problems; ONNX integration remained unresolved.
- The historical notes motivated a move to a more accessible, configurable analytical design-space exploration workflow.

## Selection of fpgaConvNet

The ZedBoard tutorial provided a working starting point for hardware/software integration and the framework supported analytical evaluation of multiple CNNs against FPGA resource descriptions. The subsequent work concentrated on adapting this toolflow, rather than implementing dynamic model switching or runtime partial reconfiguration.

No standalone preliminary KCU105 or KV260 source projects are included in this selection. The claims above describe the reported exploration, not independently rerun experiments. The original internal notes and private correspondence are intentionally excluded.
