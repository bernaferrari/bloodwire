# Earlier editor screenshots

These screenshots show the 0.5 series. Bloodwire 0.6 has a new toolbar, icon and color themes. The [current guide](../README.md) covers the controls.

## Half adder

![The half adder with A high, B low, Sum high and Carry low. The matching truth table row is highlighted.](images/editor.png)

## Try it

![The Examples browser showing a working pixel heart and its clock](images/examples.png)

## Follow a signal

| Insert a gate on one branch | Find every pin on the signal |
| --- | --- |
| ![Quick add lists compatible gates and the pins that will connect](images/quick.png) | ![A drives both XOR and AND, with each branch highlighted](images/network.png) |

![Two control wires crossing a bundle of four data bits in Parity monitor](images/tunnels.png)

## Follow a signal

![The signal debugger shows the current value, the reason for it and the pins that drive it](images/explain.png)

## Edit a bus

![The four-bit ALU with an editable row of bits and signed and unsigned readouts for A](images/bus.png)

## Change a gate and test it

| Replace a gate in place | Compare expected and observed outputs |
| --- | --- |
| ![Compatible replacement gates and pin names](images/replacement.png) | ![A deliberately incorrect Sum expectation flagged on the first row](images/bench.png) |

## Work with reusable chips

![Inspecting one of the two half adders while driving the parent full adder](images/live.png)

## From a truth table to a working chip

| Edit the first output of a circuit | Label and color a reusable chip |
| --- | --- |
| ![Truth table builder previewing the Sum output of a full adder](images/builder.png) | ![Preview of a half adder chip with named pins and six accent colors](images/chip.png) |

## From a formula to a working chip

| Inspect a Boolean function | Follow an eight-instruction program |
| --- | --- |
| ![Karnaugh map of the sum and carry functions of a full adder](images/map.png) | ![Tiny CPU timing trace with program counter, operand and accumulator buses](images/trace.png) |

## Debug a clocked circuit

![The overview locates a zoomed-in region of the Tiny CPU circuit](images/overview.png)

| Replay from an earlier tick | Inspect memory |
| --- | --- |
| ![Trace retains future samples while the board shows tick 10](images/replay.png) | ![The memory editor shows startup and live words and the range controls](images/memory.png) |

## Work with bytes and hardware

| Follow a pulse through gates | Connect a circuit to a board |
| --- | --- |
| ![Gate timing for a half adder](images/timing.png) | ![Physical pin mapping for a full adder](images/fpga.png) |

## Five wiring puzzles

![Four NANDs puzzle with open pins on the schematic and a four-row test panel](images/puzzle.png)
