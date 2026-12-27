# Synchronous FIFO Verification (SystemVerilog)

Self-checking, class-based testbench for an 8-bit, 16-deep first-word fall-through FIFO.

## Architecture
`driver -> interface -> DUT`, and `monitor -> mailbox -> scoreboard` (queue reference model).

## Verification plan
| Feature | How it is checked |
|---|---|
| Data ordering and integrity | Scoreboard compares `dout` with the model |
| `full` / `empty` flags | Scoreboard, every cycle |
| Overflow / underflow protection | SVA assertions |
| Corner cases hit | Manual coverage counters for full, empty, write when full, read when empty, simultaneous read/write |

## Run
Needs Verilator 5 and make:

    make sim

## Result (Verilator 5.020)
2000 cycles of random traffic: 5436 checks, 0 errors, all five coverage scenarios hit.

## Possible extensions
- Reset during traffic
- Parameterised testbench for other widths and depths
- SystemVerilog covergroups and a UVM version
