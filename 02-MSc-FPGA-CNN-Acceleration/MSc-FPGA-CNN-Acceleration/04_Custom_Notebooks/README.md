# Custom notebooks

These three notebooks are the original recovered files, including historical outputs. No source code or output cells have been rewritten for publication.

| Notebook | Purpose |
|---|---|
| `8_All_In_One_ONNX.ipynb` | Integrated workflow adapted from tutorials 2.1–5, shared model and platform selection, optimisation, HLS and artifact archiving. |
| `9_Custom_End_To_End.ipynb` | Simplified ONNX-input workflow adapted from tutorial 1. |
| `Py_To_ONNX.ipynb` | Standalone Python/PyTorch model and checkpoint conversion utility. |

See [comparisons](comparisons/README.md) for source comparison and attribution. Tutorial-derived code retains the supplied upstream MIT licence (`UPSTREAM_LICENSE.txt`). The source tutorials are available [at the comparison revision](https://github.com/AlexMontgomerie/fpgaconvnet-tutorial/tree/16bc7987878d79c5705b2c813f6c426e46112be6/tutorial).

## Running / interpretation

See [environment setup](../docs/Environment_Setup.md). The historical notebooks expect a working directory containing `ProjectFiles/` and a compatible installed fpgaConvNet environment. The platform files are stored in section 03 to make the individual contribution clear. Copy the selected platform descriptions into `ProjectFiles/platforms/` before running. The original datasets, model weights, custom ONNX files, and generated build directories are not bundled. Notebook 9 additionally needs the ONNX model and report directories described in the setup notes. The Python-to-ONNX notebook needs the selected model definition and checkpoint supplied separately; its saved ViT export failed and is not evidence of a successful conversion.

The integrated notebook is byte-identical to the MobileNetV2 x0.5 historical archive copy in section 06, retained there as experiment evidence. The other archived notebook records the VGG16-BN experiment. Saved software inference and HLS outputs do not establish complete-network FPGA correctness. ONNX Runtime reference evaluation is implemented in the separate host code in section 05, not an executable step of this notebook. Do not execute historical artifacts without reviewing the documented limitations.
