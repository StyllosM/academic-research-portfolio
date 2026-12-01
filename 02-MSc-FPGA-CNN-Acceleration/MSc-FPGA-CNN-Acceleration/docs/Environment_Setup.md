# Environment setup and historical execution notes

Adapted from the original handover README, Linux command notes, and supplied upstream setup instructions. These are historical reproduction guidance, not a tested turnkey installation. No private local drive paths or contact details from the handover are included.

## Historical environment

The main fpgaConvNet workflow used native Ubuntu Linux and Vivado/Vivado HLS 2019.1, with a Python/Jupyter environment. The upstream tutorial setup uses Python 3.10, Miniconda, Graphviz, protoc, Vivado 2019.1 and its Y2K22 patch. The separate host interface notes used Python 3.8. The earlier KCU105/KV260 exploration used newer Vivado/Vitis versions and is not the final workflow environment.

Use the [upstream getting-started instructions](https://github.com/AlexMontgomerie/fpgaconvnet-tutorial/tree/16bc7987878d79c5705b2c813f6c426e46112be6/tutorial/0_get_started) as guidance, but pin the component revisions below. The original setup/launch scripts clone or pull current branches, so blindly running them may change the recovered versions. A full package version lockfile is not available.

| Component | Recovered Git revision |
|---|---|
| [fpgaconvnet-model](https://github.com/AlexMontgomerie/fpgaconvnet-model) | `edfbeb6189acd7a1fe331d0e408bd9cc520b8eab` |
| [fpgaconvnet-optimiser](https://github.com/AlexMontgomerie/fpgaconvnet-optimiser) | `29a0b9a73043261b3e6032cd9b67e5c10d90f227` |
| [fpgaconvnet-hls](https://github.com/AlexMontgomerie/fpgaconvnet-hls) | `81b6f271a361c36d1683f256baf55d63f2bddb7e` |
| [fpgaconvnet-torch](https://github.com/Yu-Zhewen/fpgaconvnet-torch) | `b1f1bba4a5e10da6cd81da361c433c2463591c46` |

Clone each dependency separately and check out the listed commit. Apply the historical patch to the model repository only; see [section 02](../02_fpgaConvNet_Modifications/README.md). Follow the upstream package installation guidance (including the HLS submodules, `make torch-cpu` where appropriate, and editable installation of model, optimiser and HLS). The Torch repository must be available on `PYTHONPATH` as expected by its notebooks. Do not automatically update these checkouts during launch. Python/ONNX/PyTorch/NumPy versions may need compatible choices; no exact environment freeze was recovered.

## Notebook workspace

Work in a separate scratch directory. From the repository root, an example setup is:

```bash
mkdir -p ../msc-workspace/ProjectFiles/{platforms,dataset/cifar10,onnx/fp16,onnx/bfp8,reports/sa,reports/gp,reports/vgg16_bn,hls_builds}
cp 04_Custom_Notebooks/*.ipynb ../msc-workspace/
cp 03_FPGA_Platform_Descriptions/*.toml ../msc-workspace/ProjectFiles/platforms/
cp 03_FPGA_Platform_Descriptions/upstream_reference/zedboard.toml ../msc-workspace/ProjectFiles/platforms/
cd ../msc-workspace
jupyter notebook
```

This creates directories, not datasets or model files. Acquire the appropriate datasets and pretrained models from their original sources (e.g. [pytorch-cifar-models](https://github.com/chenyaofo/pytorch-cifar-models)) subject to their terms, or use your own files. Review each notebook cell before execution. For notebook 9, put the intended ONNX model at `ProjectFiles/onnx/<network_name>.onnx` and reconcile the configuration path and port width before HLS. For the conversion notebook, select a valid Python model definition and corresponding checkpoint. Do not rely on stale saved outputs as proof of successful execution.

## Separate host software environment (historical commands)

```bash
conda create -n single_layer_tutorial python=3.8 -y
conda activate single_layer_tutorial
conda install pyserial numpy matplotlib -y
conda install -c conda-forge onnxruntime
```

The original tutorial used a serial device such as `/dev/ttyACM0`; permissions and device names depend on the machine. The recovered custom host/embedded code is evidence only and must not be executed unchanged because its output buffer and interface do not match the implemented accelerator partition. See [section 05](../05_Hardware_Implementation/README.md).

## Earlier Vitis AI exploration

Historical notes record using a Vitis AI Docker image or building one from the upstream recipes, board application management through `xmutil`, and attempts with PyTorch and ONNX. These are preliminary investigations, not prerequisites for the final fpgaConvNet workflow. Refer to the appropriate historical vendor documentation rather than pulling an unpinned `latest` image or installing obsolete board packages blindly.
