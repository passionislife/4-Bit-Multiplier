# Design and Verification of a 4-Bit Multiplier

Two 4x4 unsigned multipliers written in Verilog (8-bit product), verified with a
self-checking testbench using **Icarus Verilog** and **GTKWave**, edited in **VS Code**.

| Design | File | Style |
|---|---|---|
| Structural array multiplier | `src/array_multiplier_4bit.v` | 16 AND gates + 3 ripple carry adders (built from full adders) |
| Shift-and-add multiplier | `src/shift_add_multiplier_4bit.v` | Combinational, no FSM, no clock |

## Project layout

```
multiplier_4bit/
├── src/
│   ├── full_adder.v                 1-bit full adder (xor / and / or gates)
│   ├── ripple_carry_adder_4bit.v    4 full adders chained
│   ├── array_multiplier_4bit.v      structural array multiplier
│   └── shift_add_multiplier_4bit.v  shift-and-add multiplier
├── tb/
│   └── tb_multiplier_4bit.v         self-checking testbench, writes the VCD
├── docs/
│   ├── expected_console_output.txt  what the terminal should print
│   ├── expected_waveform_directed.png
│   └── expected_waveform_sweep.png
├── build/                           generated .vvp and .vcd go here
├── .vscode/                         tasks, settings, extension recommendation
├── filelist.f                       compile order for iverilog
└── Makefile
```

## Setup

- **Windows:** install Icarus Verilog (the installer includes GTKWave) and tick "Add to PATH".
- **Ubuntu/Debian:** `sudo apt install iverilog gtkwave`
- **macOS:** `brew install icarus-verilog gtkwave`
- In VS Code, install the recommended **Verilog-HDL/SystemVerilog** extension (`mshr-h.veriloghdl`).

Check with `iverilog -V` and `gtkwave --version`.

## Run

Open the `multiplier_4bit` folder in VS Code (so paths resolve from the project root).

**VS Code:** `Ctrl+Shift+P` > *Tasks: Run Task* > `3. Open waveform (GTKWave)`
(it compiles, simulates, then opens GTKWave). `Ctrl+Shift+B` compiles only.

**Terminal (any OS):**
```
iverilog -g2012 -o build/multiplier_4bit.vvp -c filelist.f
vvp build/multiplier_4bit.vvp
gtkwave build/multiplier_4bit.vcd
```

**Linux/macOS/WSL with make:** `make`, `make wave`, `make clean`

## What the testbench does

- **Phase 1:** 10 directed vectors (0x0, 1x1, 2x3, 3x5, 5x5, 7x9, 10x12, 13x11, 15x1, 15x15), printed as a table.
- **Phase 2:** all 16 x 16 = 256 input combinations.
- Each vector is held for 10 ns. The reference is `a * b`; both multipliers are compared against it.
- Total: 266 vectors, 2660 ns of simulation. Ends with a PASS/FAIL summary.

Expected terminal output: see `docs/expected_console_output.txt`.

## Viewing the waveform in GTKWave

1. In the left **SST** pane, click `tb_multiplier_4bit`.
2. Select `a`, `b`, `expected`, `p_array`, `p_shift`, `array_ok`, `shift_ok` and click **Append**.
3. Select the bus signals, right-click > **Data Format** > **Decimal**.
4. Use **Zoom Fit**, or zoom to 0 - 100 ns to see the directed vectors.

What you should see:

![Directed vectors](docs/expected_waveform_directed.png)

![Exhaustive sweep, a = 3](docs/expected_waveform_sweep.png)

`p_array`, `p_shift` and `expected` carry the same value in every slot, and `array_ok` / `shift_ok`
stay high for the entire run.

## How the array multiplier works

Partial product row `i` is `a & {4{b[i]}}`. Stage 1 adds `pp0 >> 1` to `pp1`; each later stage
adds the previous result shifted right by one to the next row. Bit 0 of every stage's sum is a final
product bit (`product[1]`, `[2]`, `[3]`), and the last stage's remaining bits plus its carry give
`product[7:4]`.

## Resume mapping

- Two 4-bit multipliers in Verilog (structural array + shift-and-add) -> `src/`
- AND gates, full adders, ripple carry adders, 8-bit product -> `array_multiplier_4bit.v`, `full_adder.v`, `ripple_carry_adder_4bit.v`
- Testbench + Icarus Verilog + GTKWave verification -> `tb/tb_multiplier_4bit.v`, `build/multiplier_4bit.vcd`
