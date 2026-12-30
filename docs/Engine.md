# Simulation in Bloodwire

Bloodwire evaluates digital logic in Blood. A net carries 1 to 64 bits. Each component decides how to interpret them. The solver models ideal logic and simultaneous sampling on clock edges. Electrical timing, propagation delay in seconds, setup and hold time, analog voltages and metastability are outside its scope.

## Following a signal

Each tick advances every clock in the project by one step. By default a clock alternates low and high, so two ticks make a full cycle. A clock signal can also come from a switch, a chip or another logic output. Flip-flops, registers, counters, random sources and RAM respond to the **Clock edge** selected for each part. Rising, the default, needs a known 0 followed by a known 1. Falling needs a known 1 followed by a known 0. The startup level alone never triggers a write.

- A floating input has no active driver. A disabled tri-state output is floating. **Pull-up** and **Pull-down** supply all ones or all zeros when their input floats.
- An unknown signal can have some known bits. Split a bus to inspect each bit. Joining a known one to a floating bit keeps that known bit. A controlling zero on an AND or one on an OR determines that lane even if another input is unknown.
- A fault can mean incompatible widths, conflicting drivers, an invalid encoder input or division by zero. A multi-driver bus can use two identically named **Tunnel** parts, each fed by a tri-state buffer. Enable just one driver at a time. Labels are local to the sheet instance.
- The solver preserves stable feedback between input changes. A cross-coupled NOR latch can start unknown until a Set or Reset pulse establishes a state. A circuit that keeps changing past the work limit raises a diagnostic.

## Clocks

Set the low and high durations independently from 1 to 65,535 ticks. The period is their sum. Phase advances the clock by 0 to 65,535 ticks and wraps around the period. An initial value of 0 starts at the beginning of the low interval. An initial value of 1 starts at the beginning of the high interval. Phase is applied after choosing that starting position.

Here is a clock with three low ticks and two high ticks. Each row shows the level after reset, followed by seven simulation steps.

| Initial value | Phase | Tick 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 0 | 0 | 0 | 0 | 0 | 1 | 1 | 0 | 0 | 0 |
| 1 | 0 | 1 | 1 | 0 | 0 | 0 | 1 | 1 | 0 |
| 0 | 4 | 1 | 0 | 0 | 0 | 1 | 1 | 0 | 0 |

All instances, including clocks in nested chips, share the same tick count. Registers on coincident edges read the same snapshot before publishing their new values. Reset returns every clock to tick zero. Existing drawings omit the optional `clock_low`, `clock_high` and `clock_phase` fields and retain the original 1, 1, 0 settings.

For a separate study of propagation time and short pulses in combinational circuits, see [Gate timing](Timing.md).

## Pin guide

In the tables, `W` means the configured word width. Unless a width appears in parentheses, a data pin carries W bits. Pin lists follow the unrotated symbol from top to bottom.

| Component | Inputs | Outputs and behavior |
| --- | --- | --- |
| Input, button, constant, power, ground | None | The selected word, a momentary value, a fixed word, all ones or all zeros |
| Clock | None | One bit with configurable low and high durations, initial value and phase |
| Output, probe, LED, hex, seven-segment, RGB, matrix | A | Read the input word. Only Output becomes a public output on a chip. |
| Tunnel | A | Shares its driver with other tunnels of the same nonempty label |
| Splitter, join | Word or W bits | Least significant lane first |
| NOT, buffer, reverse | A | Bitwise complement, buffered value or reversed bit order |
| AND, OR, XOR, NAND, NOR, XNOR | 2 to 32 words | Bitwise result. XOR is odd parity across input words on each lane. |
| Odd, even, popcount | A | Odd parity (1), even parity (1) or the count of set bits, wide enough to represent W |
| Tri-state | A, enable (1) | A while enabled, otherwise floating |
| Controlled NOT | A, enable (1) | Inverted A while enabled, otherwise floating |
| N transistor (NMOS) | A, G (1) | Passes A when G is high, otherwise floating |
| P transistor (PMOS) | A, G (1) | Passes A when G is low, otherwise floating |
| Transmission gate (CMOS) | A, N (1), P (1) | Passes A if N is high or P is low. Floats when N is low and P is high. |
| Mux | 2 to 32 data words, then select | The word at the zero-based index. An unused index gives zero. |
| Demux | A, select | 2 to 32 outputs. The selected output gets A and all others get zero. An unused index gives all zeros. |
| Bit selector | A, index | The indexed bit (1), counting from the least significant bit. An unused index gives zero. |
| Slice | A | The selected number of bits starting at First bit, padded on the left with zeros if necessary. |
| Sign extend, zero extend | A | A wider word filled with copies of the sign bit or with zeros. A narrower output keeps the low bits. |
| Decoder | Index | 2 to 32 one-bit outputs, selected line high. Out-of-range index lights none. |
| Encoder, priority | 2 to 32 one-bit inputs | Index and valid (1). Priority chooses the highest asserted index. The regular encoder faults on multiple asserted inputs. |

A selector or index uses the smallest number of bits needed to address its choices, with a minimum of one bit. A five-channel mux has a three-bit select input. Select values 5, 6 and 7 return zero. If a select line is unknown, the mux keeps every output bit that agrees across all possible choices.

Slice uses a fixed zero-based offset between 0 and 63. Set First bit to 4 and Output bits to 4 to take the high nibble of a byte. For a position that changes during simulation, use Bit selector. Both extension components and Slice have independent input and output widths of 1 to 64 bits.

| Arithmetic | Inputs | Outputs |
| --- | --- | --- |
| Add, subtract | A, B, carry or borrow in (1) | Low W bits of the result and carry or borrow out (1). An unwired carry or borrow input defaults to zero. |
| Multiply | A, B | Low W bits and high W bits of the full 2W-bit product |
| Divide | A, B | Quotient and remainder |
| Compare | A, B | Greater, equal, less, one bit each |
| Negate | A | Two’s complement modulo 2 to the power W |
| Shift, rotate | A, amount | Left and right results. Shifts fill with zero, rotations wrap modulo W. |
| Arithmetic right shift | A, amount | Copies the most significant bit into vacated positions. |
| Barrel shifter | A, amount, Op (3) | One result chosen by Op. 0 shifts left, 1 shifts right, 2 shifts right with sign extension, 3 rotates left, 4 rotates right. Other codes return zero. |

**Operands** selects unsigned or two’s complement arithmetic for Multiply, Divide and Compare. Existing circuits default to unsigned. Signed division truncates toward zero. A nonzero remainder has the sign of the dividend. The quotient wraps to W bits, including when dividing the most negative number by −1. Division by zero faults both outputs. Signed multiplication keeps both halves of the full product. For example, four-bit `D × 2` gives `FA` in signed mode (−3 × 2) and `1A` in unsigned mode (13 × 2).

Amount has the same width as a bit index into A. A shift of at least W places fills the output with zeros or copies of the sign bit. A rotation by W places returns A.

| Storage | Inputs | Outputs and behavior |
| --- | --- | --- |
| D latch | D, EN (1) | Q follows D while EN is high and holds the last settled value while EN is low. |
| D flip-flop, register | D, CLK (1) | Q captures D |
| T flip-flop | T, CLK (1) | Q toggles where T is high |
| JK, SR flip-flops | J and K or S and R, CLK (1) | First input sets, second resets. Both high toggles a JK bit and leaves an SR bit unknown. |
| Shift register | Serial data (1), CLK (1) | Q and current most significant bit (1). Each selected edge shifts left and inserts the serial bit at bit zero. |
| Counter, random | CLK (1) | Wrapping count or deterministic pseudorandom word |
| ROM | Address | Asynchronous read. Uninitialized addresses read zero. |
| RAM | Address, data, write enable (1), CLK (1) | Asynchronous read. The selected edge writes when enabled. |

Memory addresses can have 1 to 16 bits. RAM writes belong to the live instance. Resetting the simulation restores the initial image. The [memory editor](Memory.md) can copy the live RAM contents to this image. Text is a drawing annotation.

## Switches and latches

The transistor parts model ideal, directional switches. They pass every lane without analog threshold effects or reduced drive strength. A CMOS gate combines an N-channel and a P-channel switch in parallel. For a single enable, drive N with the enable and P with its inverse. Either conducting branch can carry the word. An unknown control leaves the result unknown unless another branch definitely conducts or the source itself floats.

A disabled switch releases the bus. Use a pull-up or pull-down to define an idle level. A floating source remains floating through an enabled switch. An enabled inverter converts a floating source into an unknown word. In Verilog the switches use conditional assignments to high impedance. Some FPGA targets restrict internal tri-state wiring, so check the target before synthesis.

A D latch has a configurable initial value. With an uncertain enable, each bit remains known only where the held and incoming words agree. The simulator settles transparent paths before edge-triggered registers sample. If data changes in the same step that enable goes low, the latch holds the previous settled word. The model does not simulate physical races at the closing edge.

## How the solver works

The first call to `settle` compiles each instance into its own nodes, driver lists and fan-out lists. A shared definition can serve many instances, each with private registers and sparse RAM writes. The child’s Input and Output parts define chip ports in creation order. Extracting a selection preserves existing controls and displays on its parent sheet and emits one interface pin per distinct crossing source, even if that source drives several destinations.

The compiler indexes each referenced sheet’s ports once. Each input stores its first driver directly. Extra drivers use a shared list, so only multi-driver pins need to resolve competing values.

Each update scans the sources for changes. A changed output writes directly to the input pins it drives, and only changed inputs schedule work. A single queue crosses chip boundaries and drains before registers sample. A register samples at most once per round and only if its clock changed. All new register values then propagate together. A derived clock can start another round. This preserves simultaneous sampling across nested sheets.

Reuse the same `Sim` for changes to input values and for ticks. Create a new `Sim {}` after editing topology, properties or definitions.

The implementation bounds the expanded circuit to 100,000 nodes, 1,000,000 combined pin slots and 64 levels of sheets. It rejects recursive definitions. A propagation pass allows 512 evaluations plus 32 per expanded node. These are engine safety limits. File import and UI limits can be tighter.

## Measuring the engine

The fixtures in [sim_bench.blood](../benches/sim_bench.blood) use the editor’s actual parts, wires, graph compiler and event queue. The Blood benchmark runner builds optimized native code. Timings exclude fixture construction, rendering, truth tables and file access.

| Workload | One measured iteration |
| --- | --- |
| `ripple64` | Toggle carry-in through 64 full adders built from 320 gates and read the resulting 64-bit word. |
| `pipeline1024` | Toggle the data input of 1,024 chained 32-bit registers, clock the chain high and low, and read the last stage. |
| `compile1024` | Compile and settle that pipeline in a new simulation, read a register and release the state. |
| `sparse4096` | Change one of 4,096 independent 16-bit inputs and read its inverter. |
| `wide512` | Compile and settle a chip with 512 input and 512 output pins and read its last output. |

From the repository root, run the fixture tests followed by the benchmarks.

```sh
blood test -k "benchmark fixture"
blood bench -k sim_ --samples 16 --warmup-ms 200 --min-ms 200
```

### Local comparison

On an Apple M2 Max with Blood 0.0.26, the table shows the median of three run medians, in microseconds per iteration. Each version ran in an engine-only package with identical fixtures and the current project model. The run order was previous, current, current, previous, previous, current. Other jobs shared the machine. The current pipeline medians ranged from 58.396 to 58.445 µs. An earlier run under heavier load varied from 59.7 to 90.5 µs. Use the same machine and a comparable load for both revisions.

| Workload | Previous (`32acdbf`) | Current | Speedup |
| --- | ---: | ---: | ---: |
| `ripple64` | 18.34 | 7.75 | 2.37× |
| `pipeline1024` | 72.86 | 58.42 | 1.25× |
| `compile1024` | 241.00 | 209.54 | 1.15× |
| `sparse4096` | 45.31 | 6.17 | 7.34× |
| `wide512` | 2,804.00 | 341.59 | 8.21× |

To repeat the comparison without changing your checkout, create two temporary packages from the repository root. The earlier revision predates the last two fixtures, so both versions use the current benchmark file.

```sh
work=$(mktemp -d)
mkdir "$work/previous" "$work/current"
for version in previous current; do
  echo 'Package { name: "loom", toolchain: "0.0.26" }' > "$work/$version/package.blood"
  cp src/model.blood benches/sim_bench.blood "$work/$version/"
done
for file in sim.blood sim_logic.blood sim_parts.blood sim_parts_tests.blood sim_tests.blood; do
  git show "32acdbf:$file" > "$work/previous/$file"
done
cp src/sim*.blood tests/sim*_tests.blood "$work/current/"
for version in previous current current previous previous current; do
  echo "$version"
  (cd "$work/$version" && blood bench -k sim_ --samples 16 --warmup-ms 200 --min-ms 200)
done
```

## Routing benchmark

The editor builds a spatial index of component bodies and notes for each routing pass. It keeps simple paths when they are clear. A blocked straight run first tries both sides of the obstruction. More complicated routes use a bounded search with a cost for turns. If the search cannot find a detour, the original path remains visible and editable. Manual bends take priority. The canvas, picking, connection preview and SVG exporter use the same obstacle rules.

[The routing fixture](../benches/route_bench.blood) has 512 wires and 1,152 parts. A buffer blocks the direct path of 128 wires. Each iteration builds the index and computes every route. It excludes fixture construction, drawing and simulation.

```sh
blood bench -k route_sheet --samples 18 --warmup-ms 300 --min-ms 300
```

Three consecutive runs of Bitloom 0.3 on an Apple M2 Max with Blood 0.0.26 produced median times of 71.8, 70.9 and 71.3 microseconds per sheet. Machine load and the number of blocked paths affect the result. This fixture measures a regular arrangement of short wires. It does not predict frame rate on a crowded schematic.

## Wire preparation during navigation

Bloodwire 0.4 keeps the routed paths and their bounding boxes in sheet coordinates on the active sheet once it reaches 48 wires. Moving a component can change unrelated routes, so the editor rebuilds these paths after a layout change. Dragging a wire segment updates just that path. Panning and zooming reuse the paths. Each draw still reads fresh signal values. A long wire stays visible whenever a segment crosses the viewport, even if both pins are offscreen.

The viewport benchmark uses the same sheet as the routing benchmark, zoomed to 100% and centered at (4096, 3072). Both versions clip the paths, look up signals and prepare drawing styles. The direct version constructs the index and recomputes routes on each iteration. The cached version starts with an existing layout. The tests also compare the visible paths and colors at four scales.

```sh
blood bench -k viewport --samples 16 --warmup-ms 200 --min-ms 200
```

On an Apple M2 Max with Blood 0.0.26, one 16-sample run produced the following timings in microseconds per iteration.

| Wire preparation | Median | 95th percentile |
| --- | ---: | ---: |
| Recompute paths | 157.27 | 408.20 |
| Reuse paths | 1.16 | 1.83 |

These measurements exclude layout edits, component drawing, simulation and GPU work. The benefit depends on how many wires are outside the viewport.
