# Experimental results

Historical research artifacts from the MSc thesis *Accelerating Deep Neural Networks with FPGAs* (2025). Original result files and their contents are preserved.

## Contents

- `Hardware_Execution_Results/`: three original terminal logs and their corresponding screenshots (WebP copies supplied for this archive).
- `Model_Evaluation_Results/`: 12 original CNN analytical evaluation logs, using the historical KCU105 configuration.
- `Model_Compatibility/`: original status log for 19 CNN configurations.
- `HLS_Results/`: selected ZedBoard-targeted optimisation reports, configurations, archived notebooks, HLS logs and partition-0 synthesis/simulation reports for MobileNetV2 x0.5 and VGG16-BN. Both experiments retain their original Partial status.

## Interpretation and limitations

- The original single-layer hardware tutorial reports MSE of approximately 1.60649e-6. The custom ONNX experiment reports differing output values. The integrated experiment reports a CPU reference prediction of 2 and FPGA output interpreted as prediction 9; it does not establish correct full-network inference. Reported hardware execution rates are not directly comparable between experiments and are not end-to-end application throughput.
- CNN evaluation logs contain analytical estimates, not measurements on a physical KCU105. Twelve models reached the reporting stage, not necessarily feasible or numerically correct hardware implementations. MobileNetV2 x1.4 reports LUT utilisation of 150.37%. The historical configuration lists 240 URAM units, although the XCKU040 has no UltraRAM; the logs report zero URAM usage. No corrected-configuration reruns are included. Some formatted BRAM estimates differ from the final resource dictionaries.
- The HLS evidence covers partition 0, not complete CNN implementations. Generated build intermediates are excluded. Consult the HLS README and original reports for verification limitations.
- Platform descriptions, modified framework source code, and Vivado implementation evidence belong in the separate platform, framework and hardware implementation directories.

This collection preserves historical results; it is not a standalone executable project. Review logs and notebook outputs for local paths and redistribution permissions before public publication.
