# Accelerating Deep Neural Networks with FPGAs

**Stylianos Mikeos — MSc in Artificial Intelligence, University of Cyprus (December 2025)**

Selected supplementary technical artifacts accompanying the MSc thesis. The collection documents adaptations to fpgaConvNet, extensions to its analytical FPGA platform library, experimental CNN workflows, and ZedBoard hardware/software integration. It preserves historical work and distinguishes personal contributions from upstream and generated material.

## Supplementary Technical Documentation

The supplementary technical report describes the local fpgaConvNet source modifications, additional FPGA target descriptions, integrated experimental workflows, hardware/software integration, evaluation results and technical limitations.

[**View / download the supplementary technical report (PDF)**](./StylianosMikeos_MSc-Thesis_Technical-Documentation.pdf)

Sections 3 and 4 of the report address the framework modifications and FPGA platform extensions directly. The corresponding source files, patch and TOML configurations are available in repository sections 02 and 03.

## Repository guide

| Section | Contents |
|---|---|
| [01 Preliminary Exploration](01_Preliminary_Exploration/README.md) | Selected preliminary KCU105 Vivado projects, source files, testbenches, constraints and implementation reports; summary of the KV260 Vitis AI tutorial investigation and toolflow selection. |
| [02 fpgaConvNet Modifications](02_fpgaConvNet_Modifications/README.md) | Four verified modified source files, exact Git baseline and unified patch. |
| [03 FPGA Platform Descriptions](03_FPGA_Platform_Descriptions/README.md) | Fourteen original additional TOML configurations; upstream ZedBoard reference. |
| [04 Custom Notebooks](04_Custom_Notebooks/README.md) | Integrated tutorial 8, simplified tutorial 9, Python-to-ONNX utility and comparisons. |
| [05 Hardware Implementation](05_Hardware_Implementation/README.md) | Modified host and embedded code, source diffs, selected Vivado reports and interface evidence. |
| [06 Experimental Results](06_Experimental_Results/README.md) | Original analytical logs, compatibility status, physical execution logs and HLS results. |
| [Environment setup](docs/Environment_Setup.md) | Pinned upstream revisions, dependencies and historical reproduction guidance. |

**Start with sections 02 and 03** to inspect the specific framework modifications and platform descriptions. Sections 04–06 provide supporting evidence. See the section READMEs and [review notes](docs/Review_Before_Publication.md) for reproduction requirements and limitations.

## Scope and limitations

- The preliminary KCU105 projects are selected exploratory artifacts, not validated standalone implementations. The digit recognition experiments use template matching rather than CNN inference. The KV260 investigation used existing Vitis AI tutorials, which are not redistributed here.
- The original fpgaConvNet algorithms and hardware generation infrastructure are upstream work. The modifications concern graph preprocessing, experimental parser fallback behaviour, shape checks and dependency workarounds. The unsupported-operator fallback does not implement those operators in hardware or establish numerical equivalence.
- The 14 target descriptions support analytical exploration. Historical values and modelling assumptions are retained. The KCU105 evaluation is analytical, not physical measurement; 12 of 19 models reached the reporting stage, with one of those 12 exceeding the configured LUT budget.
- The original single-layer hardware tutorial provided baseline validation. The recovered custom MobileNetV2 project demonstrates first-partition implementation, not correct execution of the complete classifier. Its reported hardware timing is not full-network classification latency; its output buffer mismatch is a known limitation. The HLS experiments remain partial.
- This is a selected evidence repository, not a complete self-contained or independently rerun implementation. Dependencies, datasets, model weights, bitstreams and large generated build directories are omitted. See the section READMEs for reproduction guidance and limitations.

## Attribution and licensing

The project builds on [fpgaConvNet](https://fpgaconvnet.com/) and its [tutorials](https://github.com/AlexMontgomerie/fpgaconvnet-tutorial), model, optimiser, HLS and Torch repositories. Exact recovered component revisions and the supplied tutorial comparison revision are documented in the relevant sections. Original licences are retained where upstream source is redistributed: GPL-3.0 in the model modifications, MIT for tutorial-derived material, and the original optimiser licence for the upstream ZedBoard reference. Other generated and third-party material may be subject to separate conditions; no blanket licence is asserted for the entire collection. Verify permission for public redistribution, including any university-owned material.
