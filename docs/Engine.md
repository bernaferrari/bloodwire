# Simulation in Bitloom

Bitloom evaluates digital logic in Blood. A net carries an unsigned word of 1 to 64 bits. The solver models ideal logic and simultaneous sampling on clock edges. Electrical timing, propagation delay in seconds, setup and hold time, analog voltages and metastability are outside its scope.

## Following a signal

Each tick flips the clocks once. Two ticks make one full cycle. A clock can also come from a switch, a chip or another logic output. A register only samples a known 0 to known 1 transition. Its initial value comes from the part, so opening a drawing with a high clock does not cause a spurious write.

- A floating input has no active driver. A disabled tri-state output is floating. **Pull-up** and **Pull-down** supply all ones or all zeros when their input floats.
- An unknown signal can have some known bits. Split a bus to inspect each bit. Joining a known one to a floating bit keeps that known bit. A controlling zero on an AND or one on an OR determines that lane even if another input is unknown.
- A fault can mean incompatible widths, conflicting drivers, an invalid encoder input or division by zero. A multi-driver bus can use two identically named **Tunnel** parts, each fed by a tri-state buffer. Enable just one driver at a time. Labels are local to the sheet instance.
- The solver preserves stable feedback between input changes. A cross-coupled NOR latch can start unknown until a Set or Reset pulse establishes a state. A circuit that keeps changing past the work limit raises a diagnostic.

## Pin guide

In the tables, `W` means the configured word width. Unless a width appears in parentheses, a data pin carries W bits. Pin lists follow the unrotated symbol from top to bottom.

| Component | Inputs | Outputs and behavior |
| --- | --- | --- |
| Input, button, constant, power, ground | None | The selected word, a momentary value, a fixed word, all ones or all zeros |
| Clock | None | One bit, initially the low bit of the configured value |
| Output, probe, LED, hex, seven-segment, RGB, matrix | A | Read the input word. Only Output becomes a public output on a chip. |
| Tunnel | A | Shares its driver with other tunnels of the same nonempty label |
| Splitter, join | Word or W bits | Least significant lane first |
| NOT, buffer, reverse | A | Bitwise complement, buffered value or reversed bit order |
| AND, OR, XOR, NAND, NOR, XNOR | 2 to 8 words | Bitwise result. XOR is odd parity across input words on each lane. |
| Odd, even, popcount | A | Odd parity (1), even parity (1) or the count of set bits, wide enough to represent W |
| Tri-state | A, enable (1) | A while enabled, otherwise floating |
| Mux | A, B, select (1) | Select 0 chooses A. Select 1 chooses B. |
| Demux | A, select (1) | Two outputs. The selected one gets A and the other gets zero. |
| Decoder | Index | 2 to 8 one-bit outputs, selected line high. Out-of-range index lights none. |
| Encoder, priority | 2 to 8 one-bit inputs | Index and valid (1). Priority chooses the highest asserted index. The regular encoder faults on multiple asserted inputs. |

A selector or index uses the smallest number of bits needed to address its choices, with a minimum of one bit.

| Arithmetic | Inputs | Outputs |
| --- | --- | --- |
| Add, subtract | A, B, carry or borrow in (1) | Low W bits of the result and carry or borrow out (1). An unwired carry or borrow input defaults to zero. |
| Multiply | A, B | Low W bits and high W bits of the full unsigned product |
| Divide | A, B | Quotient and remainder |
| Compare | A, B | Greater, equal, less, one bit each |
| Negate | A | Two’s complement modulo 2 to the power W |
| Shift, rotate | A, amount | Left and right results. Shifts fill with zero, rotations wrap modulo W. |

| Storage | Inputs | Outputs and behavior |
| --- | --- | --- |
| D flip-flop, register | D, CLK (1) | Q captures D |
| T flip-flop | T, CLK (1) | Q toggles where T is high |
| JK, SR flip-flops | J and K or S and R, CLK (1) | First input sets, second resets. Both high toggles a JK bit and leaves an SR bit unknown. |
| Shift register | Serial data (1), CLK (1) | Q and current most significant bit (1). Each edge shifts left and inserts the serial bit at bit zero. |
| Counter, random | CLK (1) | Wrapping count or deterministic pseudorandom word |
| ROM | Address | Asynchronous read. Uninitialized addresses read zero. |
| RAM | Address, data, write enable (1), CLK (1) | Asynchronous read. The rising edge writes when enabled. |

Memory addresses can have 1 to 16 bits. RAM writes belong to the live instance. Resetting the simulation restores the initial image. Text is a drawing annotation.

## How the solver works

The first call to `settle` compiles each instance into its own nodes, driver lists and fan-out lists. A shared definition can serve many instances, each with private registers and sparse RAM writes. The child’s Input and Output parts define chip ports in creation order. Extracting a selection preserves existing controls and displays on its parent sheet and emits one interface pin per distinct crossing source, even if that source drives several destinations.

Later input changes enqueue sources. Only changed outputs schedule their consumers. A single queue crosses chip boundaries and drains before active registers sample. New register values then propagate together. A derived clock can start another round. This preserves simultaneous sampling across nested sheets. Reuse the same `Sim` for changes to input values and for ticks. Create a new `Sim {}` after editing topology, properties or definitions.

The implementation bounds the expanded circuit to 100,000 nodes, 1,000,000 combined pin slots and 64 levels of sheets. It rejects recursive definitions. A propagation pass allows 512 evaluations plus 32 per expanded node. These are engine safety limits. File import and UI limits can be tighter.

## Reproduce the measurements

Run the benchmarks from the repository root. The fixtures in [sim_bench.blood](../sim_bench.blood) use the editor’s actual parts, wires, graph compiler and event queue. The benchmark runner builds optimized native code. Its timer excludes the window, rendering, truth-table computation and file access.

```sh
blood test -k "benchmark fixtures"
blood bench -k sim_ --samples 12 --warmup-ms 200 --min-ms 200
```

One local run with Blood 0.0.26 on an Apple M2 Max produced the following times. The machine was running other jobs. These figures describe that run only.

| Benchmark | Work per iteration | Median | 95th percentile |
| --- | --- | ---: | ---: |
| `ripple64` | Toggle carry-in through 64 full adders built from 320 individual gates. Read the resulting 64-bit word. | 0.179 ms | 0.423 ms |
| `pipeline1024` | Toggle the data input of 1,024 chained 32-bit registers, clock the entire chain high and low, and read the last stage. | 2.017 ms | 4.959 ms |
| `compile1024` | Compile and settle that pipeline from a new simulation, read one register and release the state. | 4.565 ms | 9.447 ms |

For comparison, another run with ten shorter samples on the same busy host gave medians of 0.751, 2.301 and 4.299 ms respectively. Run both versions on an idle machine with the same sample settings before drawing conclusions about a performance change.
