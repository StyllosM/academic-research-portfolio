# Tutorial source comparison

Comparison against the supplied upstream tutorial snapshot `16bc7987878d79c5705b2c813f6c426e46112be6`. The original December 2025 tutorial checkout was not independently identified, so this is a comparison baseline rather than proof of the exact historical tutorial revision.

| Notebook | Total cells | Code cells | Exact upstream code-cell matches | Other code cells |
|---|---:|---:|---:|---:|
| 8_All_In_One_ONNX.ipynb | 120 | 55 | 28 | 27 |
| 9_Custom_End_To_End.ipynb | 7 | 5 | 3 | 2 |

Matching uses code cell text after trimming surrounding whitespace, excluding Markdown and outputs. A nonmatching cell may contain mostly existing upstream code; these are not authorship percentages. Notebook 8 is compared against tutorials 2.1–2.3, 3.1–3.3, 4.1–4.3 and 5. Notebook 9 is compared against tutorial 1. Its textual code-cell diff is included for inspection (not an executable patch).

Notebook 8 integrates model selection, quantisation, ONNX export, graph parsing, partitioning, existing optimisation algorithms, reporting and HLS generation. Main adaptations are shared configuration, CPU profiling, a runtime device placement workaround, dynamic paths and experiment archiving. The optimiser algorithms and HLS generator remain upstream. The inference workaround does not compute accuracy or loss. The final archiving cell moves build artifacts and can overwrite an earlier run at the same destination; use a scratch workspace.

Notebook 9 changes the model/input dimensions, parser mode, platform selection, port width and report paths; it retains upstream greedy optimisation and HLS/simulation calls. The saved code has inconsistent report and HLS input paths and port widths (128 vs 64 bits), which must be reviewed before rerunning. The output shows an unsuccessful co-simulation attempt.
