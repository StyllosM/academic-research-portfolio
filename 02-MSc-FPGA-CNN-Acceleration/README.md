# MSc Thesis — Accelerating Deep Neural Networks with FPGAs

**University of Cyprus · MSc in Artificial Intelligence · 2025**  
**Academic supervisor:** Professor Theocharis Theocharides

## Research objective

My thesis investigated the deployment of convolutional neural networks (CNNs) on FPGA hardware, focusing on a repeatable ONNX-to-FPGA experimental workflow, hardware resource constraints, performance estimation and practical board integration.

The broader research motivation concerned adapting CNN configurations to application needs. The thesis explored static accelerator configurations; runtime switching, partial reconfiguration and a dynamic CNN scheduler were not implemented.

## Supplementary technical documentation and source code

A retrospective technical supplement (December 2026) documents the individual framework modifications, additional FPGA target descriptions, experimental workflows, hardware/software integration and recovered results in greater detail.

- [Supplementary technical documentation (PDF)](MSc-FPGA-CNN-Acceleration/StylianosMikeos_MSc-Thesis_Technical-Documentation.pdf)
- [Technical repository — source code, notebooks, configuration files and experimental evidence](MSc-FPGA-CNN-Acceleration/)
- [Integrated ONNX-to-FPGA experimental notebook](MSc-FPGA-CNN-Acceleration/04_Custom_Notebooks/8_All_In_One_ONNX.ipynb)

Sections 3 and 4 of the supplement describe the local fpgaConvNet modifications and fourteen additional FPGA platform descriptions. The corresponding files are available in sections 02 and 03 of the technical repository.

## Approach and contributions

After investigating Vivado/Vitis HLS and Vitis AI, I adopted [fpgaConvNet](https://fpgaconvnet.com/) as the primary research framework. My contributions included:

1. Consolidating and adapting the existing fpgaConvNet tutorials into an integrated Jupyter notebook for model preparation, ONNX export, parsing, partitioning, optimisation and HLS generation.
2. Introducing local parser, graph preprocessing and dependency compatibility workarounds for experimental exploration of additional CNN architectures.
3. Developing fourteen additional FPGA platform descriptions for analytical design space exploration.
4. Investigating nineteen CNN configurations, including ResNet, VGG-BN, MobileNetV2, RepVGG and ShuffleNetV2, of which twelve reached analytical reporting.
5. Adapting the Python host interface and embedded C++ application for custom accelerator experiments on ZedBoard.

The underlying framework, optimisation algorithms and accelerator generation infrastructure are contributions of fpgaConvNet and its original authors. The technical repository includes source comparisons, upstream revisions and attribution for the [original tutorials](https://github.com/AlexMontgomerie/fpgaconvnet-tutorial).

## Evaluation and results

### ZedBoard — Physical implementation and execution

The project established a single-layer tutorial baseline with FPGA/software output comparison and investigated custom accelerator integration using Vivado, host–FPGA communication and ONNX Runtime reference evaluation.

Retrospective inspection established that the recovered custom MobileNetV2 implementation corresponds to the first convolutional partition, rather than the complete classifier. The reported execution time of approximately 224 microseconds (about 4,452 accelerator executions/s) concerns this partial implementation, not full-network inference or end-to-end application performance. The recovered custom experiment exhibited an output discrepancy; correct execution of the complete classifier was not established. The supplementary report documents the interface mismatch and supporting evidence.

### KCU105 — Analytical design space exploration

The KCU105 target description was used to investigate estimated resource utilisation, partitioning, latency and throughput across CNN configurations. For example, MobileNetV2 ×1.4 exceeded the configured LUT budget (approximately 150% utilisation).

These are historical analytical estimates, not measured KCU105 inference results or proof of physical implementation feasibility.

## Reproducibility and scope

The technical repository preserves selected historical source files, configurations, notebooks and experimental outputs, including unsuccessful and partial experiments. It is not a standalone, fully validated software release. Reproduction requires the relevant upstream framework revisions, dependencies, datasets, model files and hardware tools described in the [environment setup guidance](MSc-FPGA-CNN-Acceleration/docs/Environment_Setup.md).

The original thesis and presentation are retained as submitted. The December 2026 supplementary documentation clarifies the scope of the recovered implementation and the interpretation of the experimental results.

## Files

- [Original MSc thesis (PDF)](MSc%20Thesis%20-%20Accelerating%20Deep%20Neural%20Networks%20with%20FPGAs.pdf)
- [Original MSc thesis presentation (PowerPoint)](MSc%20Thesis%20Presentation%20-%20Accelerating%20Deep%20Neural%20Networks%20with%20FPGAs.pptx)
- [Supplementary technical repository](MSc-FPGA-CNN-Acceleration/) — report, source modifications, FPGA target descriptions, notebooks, hardware implementation evidence and experimental results.

## Main lesson

The project developed my experience in hardware-aware machine learning, FPGA accelerator integration and performance/resource evaluation. It also highlighted the importance of distinguishing analytical estimates, successful hardware generation, physical execution, numerical correctness and complete application performance.
