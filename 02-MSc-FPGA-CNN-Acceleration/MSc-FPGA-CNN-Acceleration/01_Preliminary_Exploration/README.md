# 01 — Preliminary FPGA deployment exploration

This section documents the exploratory work preceding the main fpgaConvNet experiments in my MSc thesis, *Accelerating Deep Neural Networks with FPGAs*.

## KCU105 (Vivado)

The selected historical files target the Xilinx KCU105 board (XCKU040-FFVA1156-2-E). They cover initial RTL development, board interfaces and investigations of alternative accelerator deployment approaches. These are exploratory projects, not validated production implementations.

| Project | Scope | Recovered evidence |
| --- | --- | --- |
| `btn2led_kcu105` | Basic VHDL button-to-LED logic and board constraints | Successful bitstream generation recorded |
| `HDMI_KCU105` | HDMI transmitter IP configuration | Partial project; no recovered bitstream |
| `HDMI_Image_Load` | VHDL image readout, video addressing, HDMI output and I2C transmitter configuration; Python image-to-COE conversion | Successful bitstream generation; physical display operation not established by the archive |
| `KCU105_DPU_Platform` | MicroBlaze, AXI interconnect, BRAM, UART and GPIO platform exploration | Bitstream generated, but routed timing report indicates unmet constraints; no completed DPU in recovered block design |
| `cnn_conv2d_vhdl` | Experimental 3x3 convolution and ReLU on an 8x8 input, with memory interfaces and testbench | Routed reports retained; bitstream generation failed due to missing pin locations and I/O standards. Functional correctness not established |
| `digit_recognizer_vhdl` | Memory-based grayscale digit template matching using sum of absolute differences | Routed reports and simulation startup log; no completed recognition result or bitstream recovered |
| `digit_recognizer_ROM` | Binary digit template matching with ROM inputs and mismatch accumulation | Routed reports and simulation startup log; no completed recognition result or bitstream recovered |
| `mw_dl_kcu105` | Exploratory MATLAB HDL Coder board and reference-design registration, including AXI interfaces | Configuration scripts and partial Vivado project; no completed accelerator recovered |

The digit recognizers are template-matching experiments, not CNN implementations. The convolution source is experimental: repeated signal assignments within a clocked loop do not establish correct sequential pixel reads or accumulation.

## KV260 (Vitis AI)

On the Kria KV260 I explored existing Vitis AI tutorials supplied for the platform. These were learning and toolchain familiarisation exercises using existing examples, rather than original tutorial implementations. Attempts to extend the workflow to custom models encountered compiler and environment compatibility difficulties. The original tutorial projects are not redistributed here.

## Transition to fpgaConvNet

The initial experiments highlighted the effort required for manual RTL design, board-specific integration, memory and peripheral interfaces, verification, and toolchain setup. The remainder of the MSc project therefore focused on adapting fpgaConvNet for ONNX-based neural network mapping, analytical evaluation, and selected hardware experiments.

## Archive scope and reuse

`KCU105_Projects/` contains selected original source files, testbenches, constraints, project descriptors, IP configuration metadata, and historical implementation/simulation reports. Original relative paths and file contents have been preserved. The collection is not a standalone runnable Vivado project: generated IP HDL, wrappers, caches, checkpoints, bitstreams, image data and the third-party ONNX model have been omitted. Some project references therefore point to excluded files. No synthesis, simulation or physical hardware tests were rerun for this supplement.

Third-party tool and IP components remain subject to their original terms. No claim is made that every retained source file is independently authored. Review source provenance and redistribution permissions before public release; the historical project files and logs may contain local paths, machine identifiers or account information, and the image conversion script contains an original Colab link. The original archive is retained privately.
