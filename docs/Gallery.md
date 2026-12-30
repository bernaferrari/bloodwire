# Bloodwire screenshot gallery

These screenshots come from the native editor. Click a screenshot to see it at full size. Run `pnpm screenshots` from the repository root to rebuild the app and [capture these views](screenshots.sh).

[README](../README.md) · [Editor guide](Editor.md) · [Examples](Examples.md) · [Command line](CLI.md)

## Start with a working circuit

![Half adder in the Blood theme, with Sum lit and Carry off](images/editor.png)

| Step the Pixel heart clock in Examples | Preview the five color themes |
| --- | --- |
| ![Pixel heart example and its clock controls](images/examples.png) | ![Color theme picker with Violet selected](images/themes.png) |

## Wire and inspect

| Insert a gate on a branch | Find every pin on the same signal |
| --- | --- |
| ![Quick add filtered to parts compatible with a one-bit wire](images/quick.png) | ![Two highlighted branches from A to XOR and AND](images/network.png) |
| **Trace Sum to its driver** | **Replace XOR while keeping its wires** |
| ![Explain signal shows why Sum is high](images/explain.png) | ![Compatible replacement gates and pin names](images/replacement.png) |

In **Parity monitor**, each horizontal control wire bridges all four data lines. Click the raised wire to inspect the control signal or a vertical wire below it to inspect one data bit.

![Two long bridges carry Enabled and Parity bit over four data lines](images/bridges.png)

## Combine gates into chips

| Generate gates from a truth table | Design a shared chip symbol |
| --- | --- |
| ![Three-input table with simplified expressions for both outputs](images/builder.png) | ![Half adder chip preview and six accent colors](images/chip.png) |
| **Group cells on a Karnaugh map** | **Inspect one half adder inside a full adder** |
| ![Full adder with maps of Sum and Cout](images/map.png) | ![Live chip view with the parent circuit inputs on the right](images/live.png) |

## Work with buses

Open **Four-bit ALU** and click A. The bit editor shows the signed and unsigned interpretations of the same four bits. Toggle **Use XOR** to switch the display from `5 + 3 = 8` to `5 XOR 3 = 6`.

![Four-bit ALU with input A selected and the adder driving the display](images/bus.png)

## Debug a circuit

| Replay a failing test | Compare gate delays |
| --- | --- |
| ![Test bench flags the first Sum expectation](images/bench.png) | ![Gate timing for a half adder](images/timing.png) |
| **Follow a CPU trace** | **Navigate a zoomed-in circuit** |
| ![Tiny CPU with sixteen clock transitions](images/trace.png) | ![Overview in the lower right marks the visible area of Tiny CPU](images/overview.png) |
| **Return to a recorded tick** | **Compare live RAM with its startup image** |
| ![Tiny CPU restored to tick ten with later samples still visible](images/replay.png) | ![Memory viewer with hexadecimal words, range controls and search](images/memory.png) |

## Try a wiring puzzle

Build XOR from four NAND gates. **Try row** applies a failing test input. The truth table updates as you connect each gate.

![Four NANDs puzzle with open pins and four input combinations](images/puzzle.png)

## Connect to text and hardware

| Send text through a ROM | Build a voter from VHDL |
| --- | --- |
| ![Keyboard and terminal showing the uppercase output HELLO, BLOODWIRE!](images/terminal.png) | ![HDL editor with a VHDL voting circuit](images/vhdl.png) |

The [FPGA export](FPGA.md) panel assigns each input and output to a physical board pin. This example maps a full adder to three switches and two LEDs on a Basys 3.

![FPGA export with pin assignments for A, B, Cin, Sum and Cout](images/fpga.png)
