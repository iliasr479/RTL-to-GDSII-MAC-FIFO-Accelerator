# MAC unit: from RTL to GDSII in two flows

One multiply-accumulate (MAC) design, written in Verilog and taken all the way to chip layout twice: once with commercial Cadence tools at 45 nm, and once with the open-source OpenROAD flow at 130 nm.

A MAC unit multiplies two numbers and adds the result to a running total. AI workloads are mostly this one step, repeated billions of times, so it is a good place to learn how a chip is really made.

| Commercial flow, 45 nm | Open-source flow, 130 nm |
| --- | --- |
| ![Cadence layout](images/mac-cadence-layout.webp) | ![OpenROAD layout](images/mac-openroad-chip.webp) |

## The design

`rtl/mac_unit.v` has:

- a width you can set (8, 16 and 32 bits were tested), with an accumulator of twice the width plus 8 guard bits
- signed and unsigned modes
- a ready/valid handshake on the input and the output, holding its result while the next block is busy

## Results at 16 bits and 100 MHz

| | Commercial | Open source |
| --- | --- | --- |
| Tools | Cadence Genus and Innovus | Yosys and OpenROAD |
| Process kit | GPDK045, 45 nm | IHP SG13G2, 130 nm |
| Cells after synthesis | 778 | 3,652 |
| Highest core density | 94.5% (47 × 47 µm) | 85.2% (core only) |
| Setup slack | 0.001 ns | 2.729 ns |
| Design rule errors | 0 | 0 |
| RTL to layout | about 1.5 hours | about 7 minutes |

The two processes are different, so these numbers compare whole flows, not tools alone. The open-source timing and run time are for the chip version with its pad ring. These are finished layouts, not manufactured chips.

![Comparison of the two flows across widths](images/crossflow.png)

Cadence results at each width:

![Cadence results by width](images/cadence_width.png)

The densest open-source core, without its pad ring:

![OpenROAD core layout](images/mac-openroad-core.webp)

## Files

| Path | What it is |
| --- | --- |
| `rtl/` | The Verilog used by both flows |
| `cadence/` | Genus synthesis script and timing constraints. Set the library path to your own copy of the process kit |
| `openroad/design/` | OpenROAD-flow-scripts setup: core only, and a chip with an 83-pad ring |
| `openroad/scripts/` | Scripts for the sweeps, the density runs and the final layouts |
| `results/` | Final numbers from both flows as CSV |

The full data, including every sweep run and its reports, is on [Mendeley Data](https://doi.org/10.17632/9h996rshsm.2). The Cadence process kit is not included, because it has its own license.

The 16-bit FIFO and the functional coverage runs were also done in Cadence. Those files are not included here.

## Run the open-source flow

1. Install [OpenROAD-flow-scripts](https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts) with its Docker image.
2. Copy `openroad/design/ihp-sg13g2/*` into `flow/designs/ihp-sg13g2/` and `openroad/design/src/*` into `flow/designs/src/`.
3. From the `flow` folder, run:

```
make DESIGN_CONFIG=./designs/ihp-sg13g2/mac_core/config.mk MAC_W=16
```

The scripts save their results under `~/mac_openroad`. Set `MAC_WORK` to use another folder.

## Paper and team

Presented at ICECE 2026 as "Synthesis Constraint Sweep and Physical Implementation of a Parameterized MAC Unit: Cross-Toolchain Validation on Commercial 45 nm and Open-Source 130 nm Processes".

Mohammad Al Hosan Kanon, Ilias Ahmad, Sheikh Tariful Islam, Nafis Sadik, Sohan Ahmed Rifat, Md. Alamgir Islam and Archishman Sarkar.

The work began as a course project for EEE 468, VLSI Laboratory, BUET, which also included a 16-bit FIFO shift register.

## License

The design files, scripts and data here come from the Mendeley dataset above, shared under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). You may reuse them if you credit the authors, link to the license and say what you changed.

**A request:** please tell Ilias Ahmad before you use this work, by [opening an issue](https://github.com/iliasr479/RTL-to-GDSII-MAC-FIFO-Accelerator/issues) here. This is a courtesy, not a condition of the license.
