# Bitloom

A native digital circuit editor and simulator written in [Blood](https://github.com/anomalyco/blood). Build a chip, drive its inputs from a truth table, then watch it work inside a larger circuit. The editor, solver, command line and tests run locally.

![The half adder in Bitloom with A high, B low, Sum high and Carry low. The matching truth table row is highlighted.](docs/images/editor.png)

## Try it

Open **Bitloom.app** from the local `out` folder, or run `blood run` in this checkout. The first circuit is a working half adder.

1. Click **B**. Both inputs are now high. Sum switches off and Carry lights up. Reading Carry then Sum gives binary `10`.
2. Click **Play all rows** or choose any row yourself. **Map** shows the same inputs in Gray order. Select a high cell to see a group and its simplified term.
3. Press **⌘G** to turn the gates into a chip. Name it and press Return. Double-click the chip to edit the shared definition. Switch back with the tabs.
4. Try **Puzzles** for five wiring challenges, or open **Examples → Tiny CPU**, choose **Trace** and press Space.

Use **⇧⌘P** to search commands, or right-click a part, wire or empty space to see actions for that spot. Hover over a toolbar icon to see what it does in the status bar. The **Project** menu holds files, design tools and exports.

In **Examples**, hover or use ↑ and ↓ to preview any of the 15 designs. Press Space to try the preview. You can write a word to memory, advance a clock or flip an input. Press Return to open the original circuit. Experiments in the preview stay separate from your work.

![The Examples browser showing a working pixel heart and its clock](docs/images/examples.png)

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
| Drag a component from the library, or click it and then click the grid | Press R to rotate the preview. Line up the pins using the guides. Hold Shift on placement for another copy. |
| A, double-click the grid or click + beside Components | Search with **Quick add**. Use ↑ and ↓ to pick a match, Return to place it or Esc to cancel. |
| Drag a pin onto empty space | Choose a compatible part or chip. Bitloom places it, matches the bus width and connects it in one undoable edit. |
| Type a width or mode into search | Try `8-bit signed multiplier`, `16b input` or `falling register` in Quick add or the library. A `3-bit decoder` has eight outputs. |
| X | [Replace a component](docs/Replace.md) with one that fits every connected and unused pin. |
| ⌘B | Open the [test bench](docs/TestBench.md) to edit expectations and replay a failing case. |
| Double-click a wire | Insert a component on that branch. Pick a segment away from a crossing. |
| ⌘K / ⌘F | Search the parts library or find labels, chips and parts across every sheet. Press Return to jump to a match. |
| Hover over a pin | See its name, direction, width and value. |
| Drag pin to pin, or click both ends | Connect in either direction. Connecting to an occupied input replaces its previous source. |
| Drag a wire segment | Move a horizontal run up or down, or a vertical run left or right. A straight connection gains bends while its pins stay fixed. |
| E | [Explain the selected signal](docs/Signals.md) and follow its drivers. |
| Click an input | Toggle a single bit or open the bit editor for a bus. Shift-click to select without toggling. |
| Drag on the background or Shift-click | Select several components. |
| R, arrow keys, ⌘D, Delete | Rotate, nudge, duplicate or remove the selection. |
| ⌘C / ⌘X / ⌘V | [Copy, cut or paste](docs/Transfer.md) a group with its wires and chip definitions, even across projects. |
| ⌘Z / ⇧⌘Z | Undo or redo a design change. |
| Trackpad scroll, Option-drag or hand tool | Pan. Option-drag keeps a pending connection or rotated part ready. Use a mouse wheel, Command-scroll or the zoom controls to scale around the pointer or center. |
| M | Toggle the overview. Click or drag inside it to pan. Double-click to fit the sheet. |
| ⇧F | Zoom to selected parts or a wire. |
| ⌘1 / ⌘2 | Show or hide the library and inspector. |
| F / T | Fit the sheet or arrange its parts from inputs to outputs. One Undo restores the previous positions and bends. |
| Select two or more parts | Align a row or column. With three or more selected, use the spacing controls to distribute them evenly. |
| Drag an input pin onto a wire, or Shift-click a wire and choose an input | Branch from the same signal. Pick a segment away from crossings. |
| Space / S | Run or pause, or step one tick. On combinational designs with an input table, Run cycles the rows. |
| ⇧S | [Step back one tick](docs/Rewind.md). Use S to replay it or Space to resume. |
| Click the current sheet name or the + beside the tabs | Rename the sheet or add another circuit. |
| ⌘G | Make a reusable chip. With nothing selected, use the whole sheet. |
| Esc | Close a dialog, cancel wiring or return to analysis. |

The checkmark beside the simulation controls runs **Check circuit**. Select an issue to center its component. Pin values use green for high, blue-gray for low, X for unknown, Z for high impedance and ! for faults. Signal colors are paired with numeric values at the terminals.

## Follow a signal

Click the wire from **A** to **XOR** in the half adder. The selected branch turns orange. The branch to **AND** turns blue. The inspector lists the pins on both routes. Click any row to jump to that component, or **Watch signal** to follow the selected output in Trace. Matching named tunnels connect across the sheet. Separate pins of a splitter stay independent.

| Insert a gate on one branch | Find every pin on the signal |
| --- | --- |
| ![Quick add lists compatible gates and the pins that will connect](docs/images/quick.png) | ![A drives both XOR and AND, with each branch highlighted](docs/images/network.png) |

Hover over a wire to follow its signal. The ends light up and the status bar identifies both pins, the width and the live value. A **filled dot** joins branches. Paired curves mark where a wire passes underneath another signal. Nearby parallel wires share one **tunnel**. A faint dotted line traces the hidden signal. At very small scales or near bends, a simple gap marks the crossing.

Open **Examples → Parity monitor**. The two horizontal controls pass under all four data wires. Toggle **Parity bit** to clear **Error**. Click either tunnel entrance or the dotted line to inspect a control signal. Click a continuous vertical line to select that data bit.

![Two control wires crossing a bundle of four data bits in Parity monitor](docs/images/tunnels.png)

Automatic wires detour around parts and notes when the router finds a clear path. Choose **Reset bends** to let the router take over again after a manual edit.

To see why **Sum** is high, select it and press **E**. Follow the XOR gate to its two inputs. Press Return to locate the driver on the board. The [signal guide](docs/Signals.md) covers buses, floating pins, feedback and paths through chips.

![The signal debugger shows the current value, the reason for it and the pins that drive it](docs/images/explain.png)

## Edit a bus

Open **Examples → Four-bit ALU** and click **A**. Flip bit 3 to change the initial `0101` to `1101`. The same word reads as unsigned 13 and signed −3. Click the hex value to type `-3`, `0xD` or `0b1101`. The − and + buttons wrap at the word boundary. **Fill** sets all bits. **Invert** flips them.

![The four-bit ALU with an editable row of bits and signed and unsigned readouts for A](docs/images/bus.png)

Input edits take effect live and preserve clock state and trace history. Constant edits change the design and support Undo. Select a wire, probe or display to inspect a bus without changing it. The readout distinguishes individual unknown bits (`X`), a floating bus (`Z`) and faults (`!`).

Open **Temperature alarm** to see two’s complement arithmetic. The four bits `1101` represent −3. Select the comparator and switch **Operands** to **Unsigned**. The same bits now mean 13, and the **Above** light turns on. The multiplier and divider also support signed operands.

## Change a gate and test it

In the half adder, press **⌘B** to capture a [test bench](docs/TestBench.md) from the truth table. Close the bench. Select XOR, press **X** and [replace it](docs/Replace.md) with OR. The wires stay connected. Reopen the bench and run the original cases. **Replay case 4** shows the incorrect Sum when both inputs are high. Press **E** to follow the signal, or undo the replacement. Save cases as CSV to keep them after quitting.

| Replace a gate in place | Compare expected and observed outputs |
| --- | --- |
| ![Compatible replacement gates and pin names](docs/images/replacement.png) | ![A deliberately incorrect Sum expectation flagged on the first row](docs/images/bench.png) |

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

## Debug a clocked circuit

Open **Tiny CPU**, press **S** several times, then press **⇧S**. Watch the register values and waveform move back together. Press **S** to replay one tick. Changing a switch starts a new history from the restored state. [Rewind and replay](docs/Rewind.md) covers the limits of the history buffer and how RAM writes are restored.

Press **M** to open the overview while zoomed in. Drag the outlined window to move around the chip. Press **⇧F** to center the part you are debugging.

![The overview locates a zoomed-in region of the Tiny CPU circuit](docs/images/overview.png)

Open **Both clock edges** and step twice. One counter advances on the rising edge, the other on the falling edge. Select a counter to change its **Clock edge**.

Clocked circuits open in **Trace**. Hover over a waveform to read all lanes at the same sample. Click twice to mark A and B and see each signal’s transitions and value change. Clear the markers with **×** to follow new samples. Trace records settled values, with hexadecimal words on buses. VCD export uses synthetic sample spacing.

Shift-click a waveform to restore a sample. **Go to A** and **Go to B** switch between pinned states. **Replay** stops at the end of the recording.

Select a component, pick a pin and choose **Watch**. In Trace, choose **Set breakpoint…** to stop on a value or change, or on either edge of a single bit. To look for a glitch between two steady states, open **Project → Gate timing**. The memory viewer compares live words with the startup image. Select RAM or ROM and click **Memory** to jump to an address, edit an initial word, load a text image or save live contents. Images use whitespace-separated hexadecimal words, optional `@address` offsets and `#` or `//` comments.

Use the [memory editor](docs/Memory.md) to fill a range with a repeating pattern, search hexadecimal words, step through live changes or copy RAM into the startup image. Applying a change to the startup image resets the simulation.

| Replay from an earlier tick | Inspect memory |
| --- | --- |
| ![Trace retains future samples while the board shows tick 10](docs/images/replay.png) | ![The memory editor shows startup and live words and the range controls](docs/images/memory.png) |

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

Choose **Project** in the toolbar to open, import, save or export a design. Use **⌘S** to save a native `.bitloom` design. **⌘O** also opens individual Forge projects, supported `.circ` circuit XML, binary `.pla` covers and combinational Verilog and VHDL subsets as copies. A failed import leaves the current design intact. Save and recovery writes use atomic replacement.

**Recent files** lists the last ten designs opened, imported or saved. Closing the window or switching projects prompts you to save design edits. Unsaved HDL source has its own close prompt. **Save as** keeps the new destination across undo and redo.

**Recover last workspace** opens a copy of the latest usable snapshot. Bitloom keeps two snapshots shared across projects. They cover circuit designs only. Save named projects and HDL files for permanent storage. Simulation history and live RAM writes are transient. See [Files and recovery](docs/Files.md) for storage paths and fallback behavior.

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
- [Lab notes](docs/Examples.md) walk through all fifteen examples, formulas, test vectors, maps and traces.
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
