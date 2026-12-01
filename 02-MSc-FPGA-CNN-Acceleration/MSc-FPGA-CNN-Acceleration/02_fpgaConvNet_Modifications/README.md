# fpgaConvNet Model — MSc thesis modifications

Historical source modifications recovered from Stylianos Mikeos's MSc thesis,
*Accelerating Deep Neural Networks with FPGAs* (December 2025).

## Upstream baseline

Repository: https://github.com/AlexMontgomerie/fpgaconvnet-model
Branch at recovery: dev
Commit: edfbeb6189acd7a1fe331d0e408bd9cc520b8eab (2024-11-05)
License: GNU GPL version 3 (upstream LICENSE reproduced here).

The four modified files are preserved byte-for-byte from the supplied local
package. The patch was generated against the recovered Git HEAD, ignoring an
unrelated executable permission change to proto/regen.sh. Both locally
preserved parser backups matched the upstream blobs exactly. parse.py was
unchanged and is excluded. No new local commits were ahead of recorded origin/dev.
The comparison covers the uploaded fpgaconvnet package, not other directories
of the original checkout.

## Changes

- parser/Parser.py: disabled explicit opset-15 conversion, pool-to-global-pool,
  and reshape-to-flatten preprocessing passes; registered BatchNorm, Transpose
  and Shape with the existing NOP converter; introduced warning/fallback paths
  for unsupported operators and missing converter entries.
- parser/onnx/passes.py: added defensive checks for unavailable shapes,
  insufficient rank and unknown dimensions to convert_reshape_to_flatten.
- models/modules/Module.py and Module3D.py: commented out XGBRegressor imports.

## Applying the historical patch

From a fresh checkout of the exact upstream revision:

```sh
git clone https://github.com/AlexMontgomerie/fpgaconvnet-model.git
cd fpgaconvnet-model
git checkout edfbeb6189acd7a1fe331d0e408bd9cc520b8eab
git apply --check /path/to/framework_changes.patch
git apply /path/to/framework_changes.patch
```

The patch and the four source files are alternative representations of the
same changes. Do not apply both. The selected files alone are not a complete
installable package; obtain the remaining corresponding source from upstream
at the commit above. Preserve the upstream copyright and licence notices.
This folder concerns the GPL-licensed model component, not the licence of
other components of the thesis repository.

## Verification and limitations

During preparation of this supplement, the patch was applied to pristine
copies of the four upstream files, and all four resulting files matched the
recovered modified files byte-for-byte. The four modified Python files also
passed Python AST parsing. No framework execution, model inference, hardware
generation or numerical equivalence tests were rerun.

The NOP fallback is an experimental compatibility workaround, not an
implementation of unsupported operators. It may discard computational or
layout semantics or fail to remove a node from the graph; it does not ensure
functional equivalence. The KeyError handler also covers errors raised inside
converter execution. The reshape checks do not comprehensively handle symbolic
dimensions or errors raised before the checks, and that pass is disabled in
the recovered Parser.py configuration. XGBoost-dependent paths may fail
because the import is disabled. Historical analytical results should be
interpreted with these limitations.

The original Git metadata, caches, unchanged source files and duplicate backups
are excluded from this selected supplement. Keep the original archive privately.
