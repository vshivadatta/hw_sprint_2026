# Synchronous FIFO in Verilog

A parameterized synchronous FIFO (first-in, first-out) buffer written in Verilog. Data written on one side comes out of the other side in the same order. The producer and consumer share a single clock, which is what makes the FIFO synchronous. Simulated on [EDA Playground](https://www.edaplayground.com/) with EPWave.

## Features

- Parameterized depth and data width (`FIFO_DEPTH`, `FIFO_WIDTH`)
- `full` and `empty` status flags
- Chip select (`cs`) and separate write/read enables
- Asynchronous active-low reset (`rst_n`)
- Simultaneous read and write in the same clock cycle
- Registered read output (`dout` is valid one clock after `rd_en`)

## Project Structure

| File | Description |
|------|-------------|
| `fifo_sync.v` | FIFO design |
| `fifo_sync_tb.v` | Testbench with three scenarios |
| `images/` | Waveform screenshot from EPWave |

## Parameters

| Parameter | Default | Description |
|-----------|:-------:|-------------|
| `FIFO_DEPTH` | 8 | Number of words stored. **Must be a power of 2.** |
| `FIFO_WIDTH` | 8 | Width of each word in bits |

## Ports

| Port | Direction | Width | Description |
|------|-----------|:-----:|-------------|
| `clk` | input | 1 | Clock, rising-edge active |
| `rst_n` | input | 1 | Asynchronous reset, active low |
| `wr_en` | input | 1 | Write enable |
| `rd_en` | input | 1 | Read enable |
| `cs` | input | 1 | Chip select. Reads and writes only happen when `cs = 1` |
| `din` | input | `FIFO_WIDTH` | Data to write |
| `dout` | output reg | `FIFO_WIDTH` | Data read, registered |
| `full` | output | 1 | High when no more words fit |
| `empty` | output | 1 | High when there are no words to read |

## How It Works

### Memory and pointers

The FIFO is a small memory array plus two pointers:

- **Write pointer (`wr_ptr`)** points to the slot where the next word will be written.
- **Read pointer (`rd_ptr`)** points to the slot the next word will be read from.

Both pointers are **one bit wider than needed to index the memory**. For depth 8, the memory needs 3 index bits, so the pointers are 4 bits. The low bits select the slot, and the extra top bit is a **wrap bit** that flips each time a pointer passes the last slot and returns to slot 0. This makes the memory behave like a circular buffer.

### Flags

```verilog
assign empty = (rd_ptr == wr_ptr);
assign full  = (rd_ptr == {~wr_ptr[FIFO_DEPTH_LOG], wr_ptr[FIFO_DEPTH_LOG-1:0]});
```

- **Empty:** all bits of both pointers match, so the reader has caught up with the writer.
- **Full:** the slot bits match but the wrap bits differ, so the writer is exactly one full lap ahead of the reader.

Without the wrap bit, "empty" and "full" would both look like `wr_ptr == rd_ptr`. The flags are continuous `assign` statements, so they always reflect the current pointers.

### Write and read

On each rising clock edge:

- **Write** (`cs && wr_en && !full`): store `din` at `fifo[wr_ptr[index bits]]` and increment `wr_ptr`.
- **Read** (`cs && rd_en && !empty`): load `fifo[rd_ptr[index bits]]` into `dout` and increment `rd_ptr`.

A write when full, or a read when empty, is ignored. Reading doesn't erase anything: a slot becomes free once the read pointer has moved past it.

### Design decisions

- **Memory is not reset.** After reset both pointers are 0, so `empty = 1` and nothing can be read. Stale contents are never visible, so clearing the array would only cost hardware.
- **Registered `dout`.** Data appears one clock after `rd_en`. This is why the waveform shows `dout` changing just after each read.
- **Power-of-2 depth.** The natural wrap of the pointers and the `full` check both depend on it.

## Running the Simulation

1. Open EDA Playground and set the language to **SystemVerilog/Verilog**.
2. Choose a simulator (e.g. **Icarus Verilog**).
3. Paste the testbench in the left pane and the design in the right pane.
4. Tick **Open EPWave after run** and click **Run**.

## Testbench

`fifo_sync_tb.v` uses two tasks, `write_data` and `read_data`. Each one aligns to the clock, drives the enables, and prints `din` or `dout` together with the `full` and `empty` flags.

| Scenario | Stimulus | What it checks |
|----------|----------|----------------|
| 1 | Write 1, 10, 55, then read four times | Basic write/read order, and a read on an empty FIFO (the fourth read must be ignored) |
| 2 | Eight times: write `2**i`, then read it back | One word in flight at a time, with `empty` toggling each iteration |
| 3 | Write nine words (`2**0` to `2**8`), then read eight | Filling the FIFO, `full` going high, and an ignored write when full, then draining in order |

## Waveform

<img width="1810" height="322" alt="fifosync" src="https://github.com/user-attachments/assets/96fe44c9-4809-4083-a737-65d7e8dbb8f2" />



### Waveform explanation

The time axis is in picoseconds (100,000 = 100 ns). The clock period is 10 ns, and the times below are approximate.

| Approx. time | Scenario | What happens |
|--------------|----------|--------------|
| 0 ns | Reset | `rst_n` is low, so the pointers and `dout` are cleared. `empty` is high and `full` is low. `rst_n` is released after the first clock edge. |
| 15–70 ns | Scenario 1: writes | `cs` goes high and `wr_en` pulses three times while `din` is 1, 10 and 55. `empty` goes low after the first write. |
| 70–145 ns | Scenario 1: reads | `rd_en` pulses four times. `dout` shows 1, then 10, then 55, one clock after each read. `empty` goes high after the third read. The fourth read is ignored, so `dout` stays at 55. |
| 145–470 ns | Scenario 2 | The counter `i` runs from 0 to 7. Each iteration writes `2**i` (1, 2, 4, ... 128) and reads it straight back, so `dout` takes each value in turn. `empty` drops after each write and rises after each read, and `full` stays low. |
| 470–650 ns | Scenario 3: writes | `i` runs from 0 to 8, giving nine write attempts. `empty` stays low and `dout` holds 128 from the previous scenario, because there are no reads yet. `full` goes high after the 8th write (around 625 ns). |
| ~630–650 ns | Overflow attempt | The 9th write has `din = 0` because `2**8 = 256` doesn't fit in 8 bits. The FIFO is full, so the write is ignored. |
| 650–810 ns | Scenario 3: reads | `i` restarts from 0 and `rd_en` pulses eight times. `full` falls at the first read (around 665 ns). `dout` outputs 1, 2, 4, ... 128 in the same order they were written. `empty` rises after the last read (around 810 ns). |

Things to notice in the waveform:

- `dout` always lags `rd_en` by one clock, because the output is registered.
- `din` and `dout` carry the same sequence, which confirms the first-in, first-out order.
- `full` is high only for a short time in Scenario 3, and it falls as soon as reading starts.

## Issues Faced and How They Were Fixed

### 1. The `if / else if` ladder skipped the read during a write

**First version:** the write, read and flag checks were all in one `if / else if` ladder:

```verilog
if (!rst_n) ...
else if (wr_en && !full) begin ... end
else if (rd_en && !empty) begin ... end
else if (...) flags ...
```

**Problem:** in an `if / else if` chain, only the first true branch runs on each clock edge. Whenever `wr_en` was active, the read branch was never reached, so a read requested during a write was silently skipped. The flag checks sat at the end of the same chain, so they only ran when no write or read was happening.

**Fix:** use two independent `if` statements inside the same clocked block, so a write and a read can both happen on one edge:

```verilog
if (cs && wr_en && !full) begin
  fifo[wr_ptr[FIFO_DEPTH_LOG-1:0]] <= din;
  wr_ptr <= wr_ptr + 1'b1;
end
if (cs && rd_en && !empty) begin
  dout   <= fifo[rd_ptr[FIFO_DEPTH_LOG-1:0]];
  rd_ptr <= rd_ptr + 1'b1;
end
```

Non-blocking assignments make the two operations independent: both use the pointer values from before the edge.

### 2. Flags were set but never cleared, and could lag the pointers

**Problem:** the old version assigned `full` and `empty` inside the ladder and only ever set them to 1. Once a flag went high, nothing brought it back down. Even a correctly cleared registered flag would be a cycle late, so a write could slip through after the FIFO had filled.

**Fix:** compute both flags continuously from the pointers with `assign`, so they are never stale and need no set/clear logic.

### 3. Incomplete reset

**Problem:** the first version cleared the memory array but never reset the pointers, so they stayed `X` and everything downstream was `X`.

**Fix:** reset `wr_ptr`, `rd_ptr` and `dout` only, and leave the memory alone. With both pointers at 0, `empty = 1`, which already blocks any read.

### 4. Syntax and typing mistakes while writing the RTL

| Problem | Fix |
|---------|-----|
| Array range written as `[0:FIFO_DEPTH-1:0]` | Changed to `[0:FIFO_DEPTH-1]` |
| Sensitivity list `posedge clk or rst_n` | Changed to `posedge clk or negedge rst_n` |
| `rd_em` typo | Changed to `rd_en` |
| `dout <= [rd_ptr[...]]` with no array name | Changed to `dout <= fifo[rd_ptr[...]]` |
| `1"b1` with the wrong quote | Changed to `1'b1` |
| Hard-coded `4'b0` for pointer reset | Changed to `0`, which works for any depth |

### 5. Testbench issues

| Problem | Fix |
|---------|-----|
| Used `DATA_WIDTH`, `data_in` and `data_out`, which don't exist in the design | Renamed to `FIFO_WIDTH`, `din` and `dout` |
| `timescale 1ps/1ns` (precision coarser than the unit) | Changed to `1ns/1ps` |
| `cs` and `din` were never initialized | Set both to 0 at the start |
| Inputs changed exactly at the clock edge, racing with the design sampling them | Added `#1` after each `@(posedge clk)` |
| `read_data` printed `dout` at the clock edge, so it showed the previous word | Added `#1` so the display shows the word that was just read |

## Lessons Learned

- In an `if / else if` chain only one branch runs per edge, so independent operations need separate `if` statements.
- Flags that depend only on the pointers are best computed with `assign`, not stored in registers.
- The wrap bit is what separates "full" from "empty".
- A registered output adds one cycle of read latency, and the testbench has to account for it.
- Drive testbench inputs slightly after the clock edge to avoid races with the design.

## FIFO Depth Calculation

The depth is chosen so the FIFO can absorb the largest burst the writer can send, given how fast the reader drains it. If it's too shallow, words are lost when `full` goes high. If it's too deep, it wastes area.

### Formula

For a burst of `B` words written back to back:

```
write time    = B / write_rate          (cycles)
words read    = write time x read_rate
depth         >= B - words read
              =  B x (1 - read_rate / write_rate)
```

Rates are in words per clock cycle. Because the FIFO is synchronous, both sides use the same clock, and the rates differ only because of how often `wr_en` and `rd_en` are active.

### Worked example

A writer sends a burst of 20 words in 20 consecutive cycles (`write_rate = 1`). The reader takes one word every 2 cycles (`read_rate = 0.5`).

| Quantity | Value |
|----------|:-----:|
| Burst length `B` | 20 words |
| Time to write the burst | 20 cycles |
| Words read in that time | 20 x 0.5 = 10 |
| Words still stored at the end | 20 - 10 = **10** |

So the depth must be **at least 10**.

### Rounding up

This design requires `FIFO_DEPTH` to be a power of 2, because the pointer wrap and the `full` check depend on it. The result is rounded up to the next power of 2: 10 becomes **16**. It's also good practice to add a margin for back-to-back bursts and for the one-cycle latency of the registered read.

| Worst-case storage needed | `FIFO_DEPTH` to use |
|:-------------------------:|:-------------------:|
| 1 to 2 | 2 |
| 3 to 4 | 4 |
| 5 to 8 | 8 |
| 9 to 16 | 16 |
| 17 to 32 | 32 |

### Relation to this project

The default `FIFO_DEPTH = 8` would not hold the 20-word burst above, because it needs 10 slots. `full` would go high and later writes would be ignored. That is the behavior Scenario 3 of the testbench shows: the ninth write arrives when 8 slots are used, and the FIFO drops it.

To size the FIFO for the example above, change the parameter when instantiating:

```verilog
fifo_sync #(.FIFO_DEPTH(16), .FIFO_WIDTH(8)) dut (...);
```

The pointers then widen automatically to 5 bits, since `FIFO_DEPTH_LOG` is computed from the parameter with `$clog2`.

## Known Limitations and Possible Extensions

- The testbench writes and reads one after the other, so no cycle has `wr_en` and `rd_en` high together. A test for simultaneous read and write would confirm the fix from issue 1 on the waveform.
- Depth must be a power of 2.
- There are no overflow or underflow flags: ignored writes and reads are silent.
- The testbench prints values but does not compare them automatically. A scoreboard with PASS/FAIL output would make it self-checking.
- A word-count output and almost-full / almost-empty flags could be added.

## Tools

- Verilog (IEEE 1364)
- [EDA Playground](https://www.edaplayground.com/) for simulation, with EPWave for waveform viewing
