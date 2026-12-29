# Bitloom

A native digital circuit editor and simulator written in [Blood](https://github.com/anomalyco/blood). Build a chip, drive its inputs from a truth table, then watch it work inside a larger circuit. The editor, solver, command line and tests run locally.

![The half adder in Bitloom with A high, B low, Sum high and Carry low. The matching truth table row is highlighted.](docs/images/editor.png)

## Try it

Open **Bitloom.app** from the local `out` folder, or run `blood run` in this checkout. The first circuit is a working half adder.

1. Click **B**. Both inputs are now high. Sum switches off and Carry lights up. Reading Carry then Sum gives binary `10`.
2. Click **Play all rows** or choose any row yourself. **Map** shows the same inputs in Gray order. Select a high cell to see a group and its simplified term.
3. Press **⌘G** to turn the gates into a chip. Name it and press Return. Double-click the chip to edit the shared definition. Switch back with the tabs.
4. Try **Puzzles** for five wiring challenges, or open **Examples → Tiny CPU**, choose **Trace** and press Space.

## Build and verify

This build targets Apple silicon macOS 15 or later. Install Clang 16+ and the official [Blood toolchain](https://github.com/anomalyco/blood). The package pins Blood 0.0.26 and the lockfile records the Blood library revisions. On a machine with the Blood launcher available, run

```sh
blood toolchain install 0.0.26
blood pkg fetch
blood test
blood check
blood lint
mkdir -p out
blood build -o out/Bitloom
./out/Bitloom
```

The pnpm scripts are optional build shortcuts. `pnpm lint` runs both Blood checks. `pnpm build:mac` builds the binary, assembles `out/Bitloom.app` and verifies a local ad hoc signature. Run `pnpm zip:mac` to package a fresh build as a ZIP. The bundle has no JavaScript runtime, web view, server or external simulator dependency. It has no distribution signature or notarization.

## Build on the grid

| Gesture | Result |
| --- | --- |
| Drag a component from the library, or click it and then click the grid | Place it on a 16-point grid. Hold Shift on placement for another copy. |
| ⌘K / ⌘F | Search the parts library or find labels, chips and parts across every sheet. Press Return to jump to a match. |
| Hover over a pin | See its name, direction, width and value. |
| Drag pin to pin, or click both ends | Connect in either direction. Connecting to an occupied input replaces its previous source. |
| Drag a wire | Adjust its bend. Select it to reset the bend or delete the connection. |
| Click an input | Flip one bit or advance a bus value. Shift-click to inspect or edit the input. |
| Drag on the background or Shift-click | Select several components. |
| R, arrow keys, ⌘D, Delete | Rotate, nudge, duplicate or remove the selection. |
| ⌘C / ⌘X / ⌘V | Copy, cut or paste a selection with its internal wires. |
| ⌘Z / ⇧⌘Z | Undo or redo a design change. |
| Trackpad scroll, Option-drag or hand tool | Pan. Use a mouse wheel, Command-scroll or the zoom controls to scale around the pointer or center. |
| F / T | Fit the sheet or arrange its parts from inputs to outputs. One Undo restores the previous positions and bends. |
| Select two or more parts | Align a row or column. With three or more selected, use the spacing controls to distribute them evenly. |
| Drag an input pin onto a wire, or Shift-click a wire and choose an input | Branch from the same signal. Pick a segment away from crossings. |
| Space / S | Run or pause, or step one clock edge. On combinational designs with an input table, Run cycles the rows. |
| Click the current sheet name or the + beside the tabs | Rename the sheet or add another circuit. |
| ⌘G | Make a reusable chip. With nothing selected, use the whole sheet. |
| Esc | Close a dialog, cancel wiring or return to analysis. |

The checkmark beside the simulation controls runs **Check circuit**. Select an issue to center its component. Pin values use green for high, blue-gray for low, X for unknown, Z for high impedance and ! for faults. Signal colors are paired with numeric values at the terminals.

## Work with reusable chips

Open **Examples → Full adder** and select either half adder. **Appearance** previews the pin names and widths. Give the chip an eight-character title such as `HA` and choose a color. Both instances and the exported schematic share the same style. The **Label** property names just the selected instance.

Choose **Draw symbol** to sketch a custom face with a pen, line or box. Undo a stroke before applying. **Inspect live instance** opens the selected chip with its actual running state. Change parent inputs or advance the clock. Double-click to descend into another instance and use Esc to return. **Project → Import chip** brings in a circuit and its dependencies from another file.

![Inspecting one of the two half adders while driving the parent full adder](docs/images/live.png)

Choose **Project → Circuits** or the list icon next to the tabs to duplicate, rename, reorder or delete a circuit. The house icon makes a circuit the first one to open. A chip must have zero instances before you can delete it. Undo restores a removed sheet and its connections.

## From a truth table to a working chip

Choose **Project → Build from truth table** to set up to four outputs for every combination of up to five inputs. Mark a cell X when either value will do. The compiler shares common gates across outputs. Try the half adder and switch the `11` row on. Watch the expression simplify to `A | B`. Press Return to lay out the new circuit on a separate sheet.

| Edit the first output of a circuit | Label and color a reusable chip |
| --- | --- |
| ![Truth table builder previewing the Sum output of a full adder](docs/images/builder.png) | ![Preview of a half adder chip with named pins and six accent colors](docs/images/chip.png) |

## From a formula to a working chip

Choose **Formula**, enter `Vote = (A & B) | (B & C) | (A & C)` and press Return. The result opens on a new sheet. A reusable circuit becomes available at the bottom of the component library on sheets that can use it without recursion. Input and Output pins keep creation order. Each instance has independent memory.

| Inspect a Boolean function | Follow an eight-instruction program |
| --- | --- |
| ![Karnaugh map of the sum and carry functions of a full adder](docs/images/map.png) | ![Tiny CPU timing trace with program counter, operand and accumulator buses](docs/images/trace.png) |

**Trace** records settled samples, with hexadecimal values on buses. VCD export uses synthetic sample spacing. Select a component, pick a pin and choose **Watch**. In Trace, set **Pause at value** for a breakpoint. To look for a glitch between two steady states, open **Project → Gate timing**. The memory viewer compares live words with the startup image. Select RAM or ROM and click **Memory** to jump to an address, edit an initial word, load a text image or save live contents. Images use whitespace-separated hexadecimal words, optional `@address` offsets and `#` or `//` comments.

## Work with bytes and hardware

Open **Project → Keyboard and terminal**, click **Add uppercase circuit**, then **Send line**. A ROM converts the keyboard bytes to uppercase. Close the terminal and edit the ROM to change how characters are translated. The [lab notes](docs/Examples.md) explain how to connect your own circuit.

| Follow a pulse through gates | Connect a circuit to a board |
| --- | --- |
| ![Gate timing for a half adder](docs/images/timing.png) | ![Physical pin mapping for a full adder](docs/images/fpga.png) |

**Project → HDL editor** lets you check Verilog or VHDL source and build editable logic. Try the **VHDL sample** to build a three-input voter. **FPGA export** packages your circuit, Verilog, board constraints and instructions for use with a separate synthesis toolchain.

## Five wiring puzzles

![Four NANDs puzzle with open pins on the schematic and a four-row test panel](docs/images/puzzle.png)

Fix a carry line, build XOR from four NAND gates, count votes, select a channel and combine two half adders. The score checks all input combinations after each edit. **Try row** drives a failing case and the bulb reveals a hint. Keep the terminal labels and their order. Save a puzzle like any circuit. The challenge score belongs to the current session.

## Files

The chevron next to **Bitloom** opens the project menu. Use **⌘S** to save a native `.bitloom` design. **⌘O** also opens individual Forge projects, supported `.circ` circuit XML, binary `.pla` covers and combinational Verilog and VHDL subsets as copies. A failed import leaves the current design intact. Save and recovery writes use atomic replacement.

Switching projects prompts you to save design edits. **Save as** keeps the new destination across undo and redo. Closing the window leaves recovery to the local copy.

The editor keeps one local recovery copy after design edits. Choose **Recover last workspace** to open it as a copy. On macOS it lives in `~/Library/Application Support/Bitloom Blood/Recovery.bitloom`. A later editing session can replace it. Save named projects for permanent storage. Simulation history and live RAM writes are transient.

## Headless tools

```sh
./out/Bitloom --truth --example 0
./out/Bitloom --check --example 1
./out/Bitloom --trace 16 --example 8
./out/Bitloom --convert --formula 'Lamp = A & !B' > lamp.bitloom
./out/Bitloom --svg lamp.bitloom > lamp.svg
./out/Bitloom --render editor.png --example 8 --view Trace
```

- [Command line](docs/CLI.md) covers checks, vector replay, conversion and exports.
- [Simulation](docs/Engine.md) lists the 66 built-in parts, pin conventions, solver behavior and reproducible benchmarks.
- [Lab notes](docs/Examples.md) walk through all twelve examples, formulas, test vectors, maps and traces.
- [File exchange](docs/Exchange.md) describes web project migration, XML translation and Verilog export.
- [Verilog](docs/HDL.md), [VHDL](docs/VHDL.md) and [PLA](docs/PLA.md) describe how to build editable circuits from text.
- [VHDL export](docs/VHDL-export.md) covers the generated entities and simulation model.
- [Gate timing](docs/Timing.md) explains the delay model and a glitch experiment.
- [FPGA export](docs/FPGA.md) covers board mapping, generated files and validation.

See the [validation guide](docs/Validation.md) for tested workflows, known limitations and ways to repeat the checks.

## Scope and license

This is a separate native implementation of the circuit-design workflow. The application and its tests use Blood with the official Blood UI, desktop and data libraries. The macOS app icon was also generated in Blood. Its source is in [macos/icon](macos/icon).

The existing MIT Bitloom project informed the workflows and interchange conventions. Development used original circuits and tests without consulting Logisim sources, binaries, assets or documentation. Full feature parity and external `.circ` compatibility have not been established. Interchange supports specific subsets. Gate timing uses illustrative delays. Hardware synthesis and programming use separate tools. The web project's 3D board, processor courses, games, classroom tools and network collaboration remain in the original project.

[MIT license](LICENSE) · [Blood license and notices](notices/blood/THIRD-PARTY-NOTICES.md)
