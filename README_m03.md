# Sequential Circuits in Verilog: D Flip-Flops and 3-bit Shift Register

A small collection of fundamental sequential logic blocks written in Verilog:

- D flip-flop with synchronous reset
- D flip-flop with asynchronous reset
- 3-bit shift register (serial-in, parallel-out)

## Project Structure

| File | Description |
|------|-------------|
| `d_ff_syncrst.v` | D flip-flop with synchronous, active-high reset |
| `d_ff_asyncrst.v` | D flip-flop with asynchronous, active-high reset |
| `shiftreg3bit.v` | 3-bit shift register with asynchronous reset |

## Design Overview

### D Flip-Flop with Synchronous Reset (`d_ff_syncrst`)

Copies `d` to `q` on every rising clock edge. The reset is checked only at the clock edge, so `q` clears to 0 on the next rising edge after `rst` is asserted. The sensitivity list contains only `posedge clk`.

| `clk` | `rst` | `d` | `q` (next) |
|:-----:|:-----:|:---:|:----------:|
| ↑ | 1 | X | 0 |
| ↑ | 0 | 0 | 0 |
| ↑ | 0 | 1 | 1 |
| no edge | X | X | no change |

**Ports:** `d, clk, rst` (input), `q` (output reg)

### D Flip-Flop with Asynchronous Reset (`d_ff_asyncrst`)

Same as above, but the reset acts immediately. As soon as `rst` goes high, `q` clears to 0, with or without a clock edge. The sensitivity list contains `posedge clk or posedge rst`.

| `rst` | `clk` | `d` | `q` (next) |
|:-----:|:-----:|:---:|:----------:|
| 1 | X | X | 0 (immediately) |
| 0 | ↑ | 0 | 0 |
| 0 | ↑ | 1 | 1 |
| 0 | no edge | X | no change |

**Ports:** `d, clk, rst` (input), `q` (output reg)

### Synchronous vs Asynchronous Reset

| | Synchronous | Asynchronous |
|---|---|---|
| Takes effect | At the clock edge | Immediately |
| Needs clock to reset | Yes | No |
| Glitch sensitivity | Low | High |
| Extra logic on D | Yes | No (dedicated reset pin) |
| Timing concern | Normal setup/hold | Recovery/removal on release |

### 3-bit Shift Register (`shiftreg3bit`)

A chain of three D flip-flops sharing one clock. On each rising clock edge, `d_in` is captured by `q1`, `q1` moves into `q2`, and `q2` moves into `q3`. An active-high asynchronous reset clears all three bits.

```
d_in → [q1] → [q2] → [q3]
        ↑ all flip-flops share clk and rst
```

Example: shifting in `1, 0, 1` starting from reset (`000`):

| Clock edge | `d_in` | `q1 q2 q3` |
|:----------:|:------:|:----------:|
| reset | | `000` |
| 1 | 1 | `100` |
| 2 | 0 | `010` |
| 3 | 1 | `101` |

Non-blocking assignments (`<=`) are used so every stage updates from the old value of the previous stage, which moves data exactly one position per clock.

**Ports:** `d_in, clk, rst` (input), `q1, q2, q3` (output reg)



## Concepts Demonstrated

- Edge-triggered behavior with `always @(posedge clk)`
- Synchronous vs asynchronous reset, using the sensitivity list
- Non-blocking assignments (`<=`) in sequential logic
- Chaining flip-flops to build a shift register

## Tools

- Verilog (IEEE 1364)
- [EDA Playground](https://www.edaplayground.com/) for simulation and EPWave for waveform viewing
