# Basic Combinational Circuits in Verilog

A small collection of fundamental combinational logic blocks written in Verilog from scratch:

- 4:1 Multiplexer
- 3:8 Decoder
- 4-bit Ripple-Carry Adder (built from 1-bit full adders)

## Project Structure

| File | Description |
|------|-------------|
| `mux4to1.v` | 4:1 multiplexer, behavioral (`always @(*)` + `case`) |
| `decoder3to8.v` | 3:8 decoder, behavioral (`always @(*)` + `case`) |
| `rippleCarryAdder_4bit.v` | 4-bit ripple-carry adder, structural (chains four `FA` modules) |
| `mux4to1_tb.v` | Self-checking exhaustive testbench for the mux |

## Design Overview

### 4:1 Multiplexer (`mux4to1`)

Selects one of four 1-bit inputs based on a 2-bit select line. Written behaviorally using `always @(*)` and a `case` statement.

| `sel[1:0]` | `y` |
|:----------:|:---:|
| `00` | `i0` |
| `01` | `i1` |
| `10` | `i2` |
| `11` | `i3` |

**Ports:** `i0, i1, i2, i3` (input), `sel[1:0]` (input), `y` (output reg)

### 3:8 Decoder (`decoder3to8`)

Takes a 3-bit input and drives exactly one of eight output lines high. Written behaviorally using `always @(*)` and a `case` statement.

| `sel[2:0]` | `d[7:0]` |
|:----------:|:--------:|
| `000` | `1000_0000` |
| `001` | `0100_0000` |
| `010` | `0010_0000` |
| `011` | `0001_0000` |
| `100` | `0000_1000` |
| `101` | `0000_0100` |
| `110` | `0000_0010` |
| `111` | `0000_0001` |

**Ports:** `sel[2:0]` (input), `d[7:0]` (output reg)

> Note: this decoder sets output bit `7 - sel`, i.e. `sel = 000` drives `d[7]`. The more common convention (`d = 8'b1 << sel`) drives `d[0]` for `sel = 000`.

### 4-bit Ripple-Carry Adder (`rippleCarryAdder_4bit`)

Adds two 4-bit numbers plus a carry-in. Built structurally from four cascaded 1-bit full adders (`FA`), where each stage's carry-out feeds the next stage's carry-in.

**Full adder equations:**

```
S    = A ^ B ^ Cin
Cout = (A & B) | (B & Cin) | (Cin & A)
```

**Ports:**

| Port | Direction | Width | Description |
|------|-----------|:-----:|-------------|
| `A_rca` | input | 4 | First operand |
| `B_rca` | input | 4 | Second operand |
| `Cin_rca` | input | 1 | Carry-in |
| `Sout_rca` | output | 4 | Sum |
| `Cout_rca` | output | 1 | Carry-out |

## Running the Simulation

All designs were simulated on [EDA Playground](https://www.edaplayground.com/). To reproduce:

1. Open EDA Playground and set the language to **SystemVerilog/Verilog**.
2. Choose a simulator (e.g. **Icarus Verilog** or **Aldec Riviera-PRO**).
3. Paste the testbench in the left pane and the design in the right pane.
4. Tick **Open EPWave after run** to view waveforms, then click **Run**.

The testbench dumps a VCD file with `$dumpfile` / `$dumpvars`, which is what EPWave uses to show the waveforms.

The mux testbench exhaustively tests all 64 input combinations (2 select bits + 4 data inputs) against a reference model and prints `PASS`/`FAIL` for each, followed by a summary.

## Concepts Demonstrated

- Behavioral modeling with `always @(*)` and `case` (mux, decoder)
- Structural modeling with module instantiation (ripple-carry adder)
- Gate-level primitives (`xor`, `and`, `or`) in the full adder
- Self-checking testbenches with a reference model

## Tools

- Verilog (IEEE 1364)
- [EDA Playground](https://www.edaplayground.com/) for simulation and EPWave for waveform viewing
