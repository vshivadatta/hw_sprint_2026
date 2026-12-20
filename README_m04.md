# 8-bit ALU in Verilog

An 8-bit Arithmetic Logic Unit built from scratch in Verilog. The arithmetic core is a gate-level ripple-carry adder/subtractor made from full adders. The ALU wraps it with logic operations and status flags (carry, overflow, zero). Simulated and verified on [EDA Playground](https://www.edaplayground.com/) with EPWave.

## Features

- Add and subtract, using one shared adder/subtractor design (`A - B = A + ~B + 1`)
- Bitwise AND, OR, XOR, NOT
- Status flags: carry, signed overflow, zero
- Structural design: `FA` (gate primitives) → `RCAdderorSub_8bit` → `ALU8bit`
- Directed and random testbench that produces a waveform

## Project Structure

| File | Description |
|------|-------------|
| `design.sv` | `FA`, `RCAdderorSub_8bit` and `ALU8bit` modules |
| `ALU8bit_tb.v` | Testbench: directed corner cases, then 40 random vectors |
| `images/` | Waveform screenshots from EPWave |

## Opcodes

| `sel` | Operation | `y` | Flags |
|:-----:|-----------|-----|-------|
| `000` | Add | `A + B` | carry, overflow, zero |
| `001` | Subtract | `A - B` | carry (no borrow), overflow, zero |
| `010` | AND | `A & B` | zero |
| `011` | OR | `A \| B` | zero |
| `100` | XOR | `A ^ B` | zero |
| `101` | NOT | `~A` | zero |
| `110`, `111` | Unused | `X` | zero is `X` |

## Design Overview

### Full adder (`FA`)

A 1-bit full adder with an extra `control` input. `B` is XORed with `control` first, so the same cell either adds or subtracts.

```
w4   = B ^ control
S    = A ^ w4 ^ Cin
Cout = (A & w4) | (w4 & Cin) | (Cin & A)
```

### 8-bit adder/subtractor (`RCAdderorSub_8bit`)

Eight `FA` cells chained through carries `c1` to `c7`. With `control_rca = 1`, every bit of `B` is inverted, and the same signal is fed into the first stage's carry-in, which supplies the `+1` of two's-complement subtraction.

### ALU (`ALU8bit`)

Two instances of the adder/subtractor run in parallel, one set to add and one to subtract. A `case` on `sel` selects which result goes to `y`, so the `case` is only a mux and no module is instantiated inside it.

### Flag definitions

- **Carry:** for add, the carry-out. For subtract, `carry = 1` means **no borrow** (`A >= B` unsigned), and `carry = 0` means a borrow occurred.
- **Overflow:** meaningful for signed arithmetic only.
  - Add: same-sign operands, result sign differs.
  - Subtract: different-sign operands, result sign differs from `A`.
- **Zero:** `1` whenever `y == 0`, for every operation.
- Carry and overflow are `0` for logic operations.

## Running the Simulation

1. Open EDA Playground and set the language to **SystemVerilog/Verilog**.
2. Choose a simulator (e.g. **Icarus Verilog**).
3. Paste the testbench in the left pane and the design in the right pane.
4. Tick **Open EPWave after run** and click **Run**.

In EPWave, set `A_alu`, `B_alu`, `y`, `sum_alu` and `diff_alu` to hex or unsigned decimal. Values shown with a leading `*` (like `*0`) are truncated because the cell is too narrow, so zoom in to see them.

## Testbench

`ALU8bit_tb.v` applies each input for 10 ns using a reusable `apply` task:

- **Directed tests per operation**, chosen to hit specific flags: `255 + 1` (carry, zero), `100 + 50` (overflow), `128 + 128` (carry and overflow), `10 - 30` (borrow), `50 - 50` (zero), `100 - (-100)` and `128 - 1` (overflow), plus patterns for AND, OR, XOR and NOT.
- **Unused opcodes** `110` and `111`, where `y` is `X` by design.
- **40 random vectors**, with `sel = i % 8`, so every opcode gets 5 random tests.

## Issues Faced and How They Were Fixed

### 1. Compile errors: "Invalid module instantiation" on every line

**Symptom:** the simulator reported dozens of `syntax error` and `Invalid module instantiation` messages.

**Cause:** `always @(*)` had no `begin ... end`, so it only covered its first statement. Everything after it (the flag assignments and the `case`) was parsed as module-level code, and the compiler tried to read each line as a module instantiation.

**Fix:** wrap the block in `begin ... end`. I also removed a duplicated `endmodule` and fixed a typo (`diff_a;u;` → `diff_alu;`).

> Tip: when you see a wall of "Invalid module instantiation" errors, look for an unclosed `begin` or a missing `begin` just before the first error line.

### 2. Other syntax and typing mistakes

| Problem | Fix |
|---------|-----|
| `flag_carry` / `flag_overflow` assigned in `always` but declared as wires | Declare them `output reg` |
| Missing comma in the port list | Added it |
| `FA` instances had the wrong port order after adding the `control` port | Updated every instance to `(A, B, Cin, control, S, Cout)` |
| `Cin` and `control` mixed up in the sum XOR (`xor x1(S, A, w4, control)`) | Changed to use `Cin` |
| Module declared inside another module | Closed each module with its own `endmodule` |

### 3. Subtraction was off by one

**Cause:** subtraction is `A + ~B + 1`. Inverting `B` is not enough, and the `+1` must come from the first stage's carry-in.

**Fix:** feed `control_rca` into the first `FA`'s carry-in, so subtraction automatically gets its `+1`.

### 4. Flags stuck and going red (latch behavior)

**Symptom:** in the first simulation, `flag_zero` sat at `1` from time 0 while `y` was non-zero, and after the first unused opcode, all three flags stayed red (`X`) for the rest of the run.

<img width="1568" height="241" alt="latch issue" src="https://github.com/user-attachments/assets/0b7c88a5-c4c9-46e0-8eab-bd390c9d1bc8" />


**Cause:** the flags were only assigned in some `case` branches. An output that isn't assigned on every path of a combinational `always` block keeps its old value, which infers a **latch**. `flag_zero` was only ever set to `1` and never cleared, and the `1'bx` assignments in the unused opcodes could never be undone.

**Fix:** assign defaults at the top of the `always` block, before the `case`:

```verilog
y             = 8'b0;
flag_carry    = 1'b0;
flag_overflow = 1'b0;
```

Because blocking assignments run in order, a branch that sets a flag overrides the default, and branches that don't set it fall back to 0.

**Result:** carry and overflow now recover after the unused opcodes and stay at 0 during logic operations (second waveform below).

### 5. `flag_zero` missed real zero results

**Symptom:** after adding defaults, the latch problem was gone, but `flag_zero` only went high for `0 + 0`. It stayed low for `255 + 1`, `128 + 128`, `50 - 50` and the zero results of AND, OR, XOR and NOT.

<img width="1568" height="240" alt="zero flag error" src="https://github.com/user-attachments/assets/cd0e8a40-f9d9-42b6-b5ea-1a9bd0c60b44" />


**Cause:** the zero condition was tied to the carry:

```verilog
if (y == 0 & flag_carry == 0) flag_zero = 1'b1;
```

That only fires for add or subtract with carry = 0. `255 + 1` has carry = 1, `50 - 50` has carry = 1 (no borrow), and the logic branches never set `flag_zero` at all.

**Fix:** zero depends only on the result, so compute it once, outside the `case`:

```verilog
assign flag_zero = (y == 8'b0);
```

(`flag_zero` becomes a plain `output` wire instead of `output reg`.)

### Final waveform

After all fixes, `flag_zero` goes high exactly when `y == 0`, `flag_carry` and `flag_overflow` pulse at the right add and subtract cases, and the only red regions are the unused opcodes `110`/`111`, where `y` is `X` by design.

<img width="1568" height="239" alt="final" src="https://github.com/user-attachments/assets/02021630-2cea-496d-9f5c-db82683796e4" />


## Lessons Learned

- A procedural block with several statements always needs `begin ... end`.
- Every output of a combinational `always @(*)` block must be assigned on every path, either with defaults at the top or in every branch, or a latch is inferred.
- A flag that depends only on the result (like zero) should be computed from the result, not inside individual operation branches.
- Subtraction in hardware is `A + ~B + 1`, and forgetting the `+1` gives an answer that is off by one.
- Carry is the unsigned flag and overflow is the signed flag. The same bits can set one and not the other.
- Positional port connections are easy to break when ports change, and named connections (`.A(...)`) are safer.

## Known Limitations and Possible Extensions

- `Cin_rca` on the adder module is declared but unused, because the first carry-in is driven by `control_rca`.
- Opcodes `110` and `111` are unused. They could become shift left and shift right.
- The testbench does not check results automatically. A reference model with PASS/FAIL output would make it self-checking.
- The design could be parameterized with `WIDTH` using a `generate` loop to support other word sizes.

## Tools

- Verilog (IEEE 1364)
- [EDA Playground](https://www.edaplayground.com/) for simulation, with EPWave for waveform viewing
