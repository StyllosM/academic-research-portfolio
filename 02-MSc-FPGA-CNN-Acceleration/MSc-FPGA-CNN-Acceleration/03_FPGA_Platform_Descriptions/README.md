# FPGA platform description extensions

The 14 TOML files in this directory are the historical additional platform descriptions supplied by Stylianos Mikeos. All are preserved byte-for-byte; each parses as TOML. `upstream_reference/zedboard.toml` is an unchanged reference from the recovered optimiser checkout (commit `29a0b9a73043261b3e6032cd9b67e5c10d90f227`), supplied for the notebook default configuration. It is not counted among the 14 additions.

The descriptions use the existing fpgaConvNet schema: `[device]` identifies the device/board, `[resources]` specifies resource budgets, and `[system]` specifies target clock, memory bandwidth, reconfiguration time and port width. Two include `[ethernet]` assumptions. They are analytical modelling inputs, not verified support packages or evidence of physical deployment on each board.

## Historical assumptions and known limitations

- `kcu105.toml` is intentionally unchanged. It specifies 240 URAM units even though the XCKU040 has no UltraRAM. The 12 analytical result logs show zero URAM usage. The effect of correcting the budget was not tested; do not infer identical results from a corrected configuration.
- Resource counts, BRAM unit conventions, board identifiers and bandwidth values have not been independently validated for every platform. All files specify 0.08255 s reconfiguration time; this is a shared modelling assumption, not measured per-board timing.
- The upstream ZedBoard description specifies a ZC702 board identifier; the recovered physical Vivado implementation identifies Digilent ZedBoard. The modelled 200 MHz target and physical 125 MHz implementation are distinct.

See the original optimiser platform directory at [the recovered revision](https://github.com/AlexMontgomerie/fpgaconvnet-optimiser/tree/29a0b9a73043261b3e6032cd9b67e5c10d90f227/examples/platforms). Retain applicable upstream attribution and licensing; the reference licence is included in `upstream_reference/`.
