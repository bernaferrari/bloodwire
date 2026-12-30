# Bloodwire 0.6.0 validation

The checks below use original designs and the earlier MIT project’s exchange conventions. They measure Bloodwire against these examples and expected results. There is no independent inventory of every feature or file variant in other editors.

| Workflow | What to try | Boundary |
| --- | --- | --- |
| Color themes | Choose a waveform under **Project → Color theme**, open a second design and relaunch. Check **Trace** and the Examples preview | All five choices persist locally. Headless captures use Blood unless you pass `--theme`. |
| Native toolbar | Check the editor and live chip view at 970 × 610 and drag through the toolbar breakpoints | The macOS window reserves the leading 100 points for the system controls. The offscreen renderer checks the reserved space and omits the controls themselves. |
| Examples | Preview **Pixel heart**, step the clock and press Return to open it | Each preview has a private simulation. The opened example starts at tick zero. |
| Navigation | Zoom to a selection, pan in the overview, search commands and open a context menu | The overview samples component positions on sheets with over 2,048 parts. |
| Wire crossings | In **Parity monitor**, hover over each end of a bridge, its raised middle and each vertical data wire. Check the same board as SVG | Nearby lines share one continuous bridge. Each continuous wire can be selected separately. At under 32% zoom, near a bend or after 48 separate spans on one route, a gap separates the wires. Branch and insertion gestures still require an unambiguous segment. |
| Wire editing | Move a vertical run, add bends to a straight wire and reopen the saved design. Move an obstacle and undo it | Manual routes support up to 12 points. The drawing cache keeps the active sheet’s geometry for sheets of 48 wires or more. |
| Schematic editing | Drag a wire into space, add an output, insert a gate on that branch and undo each step | The router searches a bounded set of detours around parts. A blocked pin or a dense layout can require a manual bend. Crossings alone never join signals. |
| Part search | Type `8-bit signed multiplier` in Quick add. Start a wire, pan with Option and finish the connection | Only parts with a compatible pin appear when extending a wire. |
| Replacement | Select XOR in Half adder, press X, choose OR and undo | [Replacement](Replace.md) needs matching widths and directions at every pin. |
| Clipboard | Copy a nested chip into a project with conflicting names, move the group and undo it | Text clipboard data includes all referenced definitions. The [transfer guide](Transfer.md) explains limits and fallback behavior. |
| Signal explanation | Follow the two half adders of the full adder separately. Locate a driver inside an instance | The [debugger](Signals.md) explains the current pin values. A register can reflect inputs from an earlier tick. |
| Rewind | Run the CPU, step back, replay a write and stop at a breakpoint | [Saved history](Rewind.md) spans up to 128 ticks or 131,072 changes. A new input or design edit clears it. |
| Signal inspection | Select an output branch, jump to another connected pin and add a watch. Compare two samples on the CPU trace | Selection follows named tunnels on one sheet. Trace keeps the last 128 settled samples. |
| Bus editing | Type a negative word, invert one bit and compare signed and unsigned readouts | Inputs update the live state. Editing a constant creates a project revision. Both accept words up to 64 bits. |
| Files | Reopen a recent design, cancel a save, check recovery after a malformed snapshot | Two shared snapshots cover projects. Save HDL drafts separately. See [Files](Files.md). |
| Hierarchy | Inspect the two chips in Full adder, toggle parent inputs, then draw a shared symbol | The live view is for inspection. Edit the shared definition to change its logic. Symbol artwork uses line segments with automatic pin placement. |
| Signed arithmetic | Toggle the comparator in **Temperature alarm**. Compare the results for `D` and `2` | A four-bit `D` is −3 in signed mode and 13 in unsigned mode. |
| Clock edge | Step **Both clock edges** twice. Restore the first tick from the trace | Only transitions between known levels count. |
| Simulation | Give two clocks different periods, run Tiny CPU, watch one pin and break on a known word | Ideal digital signals, up to 64 bits. The separate gate timing view models transport delays on acyclic combinational paths. |
| Analysis | Feed a saved CSV back to the vector checker. Build a two-output adder with don't-care cells | Exhaustive tables have a 12-input-bit ceiling and work limits. The builder handles five inputs and four outputs. Karnaugh maps handle up to six inputs. |
| Test bench | Press ⌘B in Half adder. Close the bench, replace XOR with OR and run the four original cases. Replay case 4 and explain Sum | [Save cases as CSV](TestBench.md) to keep them after closing the app. |
| Memory | Write a word in Memory bench, find the changed address and copy live RAM to startup | [Startup edits](Memory.md) reset simulation. Capture needs known RAM words. |
| Peripherals | Connect the terminal to a byte-wide port. Edit the Uppercase ROM. Inspect Memory bench after a write | The keyboard sends ASCII. Trace history and terminal buffers are session state. |
| Interchange | Export and reopen each bundled design. Compare native JSON before and after loading | XML round trips tested within Bloodwire. Some devices expand into smaller parts. External compatibility remains unverified. |
| HDL | Check the editor samples and inspect generated gates. Analyze emitted Verilog and VHDL with separate compilers | Import supports combinational subsets. Export includes sequential logic and hierarchy. The complete output language cannot be read back into gates. |
| Hardware | Generate board constraints, synthesize designs and check resources | Two board presets. Programming, hardware measurements and timing sign-off require separate tools and physical devices. |

## Independent simulation checks

For the 0.5 build, Icarus Verilog and GHDL ran the exported signed multiplier, divider and comparator for all 256 pairs of four-bit words. The results matched the Bloodwire truth table, with an unknown HDL result for division by zero. Both simulators also ran **Both clock edges** for 68 transitions. The counters advanced on alternate steps and wrapped at 16.

## Repeating the checks

Run `blood test`, `pnpm lint` and `pnpm zip:mac`. The tests exercise the native scene and input handling, desktop file-dialog adapters in memory, simulation, logic generation and exchange. For a visual check, render the same example at both window sizes.

```sh
./out/Bloodwire --mac-layout --compact --render editor.png
./out/Bloodwire --example 0 --view 'Explain signal' --render explain.png
./out/Bloodwire --example 8 --view Overview --compact --render overview.png
./out/Bloodwire --example 1 --view Live --render live.png
./out/Bloodwire --example 1 --view Live --compact --render compact.png
./out/Bloodwire --example 0 --view 'Gate timing' --render timing.png
./out/Bloodwire --example 0 --view VHDL --render source.png
./out/Bloodwire --example 0 --view Signal --compact --render signal.png
./out/Bloodwire --example 0 --view 'Quick add' --compact --render insert.png
./out/Bloodwire --example 2 --view Part --compact --render bus.png
./out/Bloodwire --example 8 --view Cursors --render comparison.png
./out/Bloodwire --example 5 --view Examples --compact --render gallery.png
./out/Bloodwire --example 0 --view 'Test failure' --compact --render bench.png
./out/Bloodwire --example 0 --view 'Replace component' --compact --render replace.png
./out/Bloodwire --example 7 --view 'Memory viewer' --render memory.png
./out/Bloodwire --example 8 --view Replay --render replay.png
./out/Bloodwire --example 14 --render bridges.png
./out/Bloodwire --example 14 --compact --render bridges-compact.png
```

The [engine benchmarks](Engine.md#measuring-the-engine) measure simulation and graph construction separately from drawing. The [FPGA guide](FPGA.md) lists the work completed with external synthesis tools. The [exchange](Exchange.md) and [VHDL](VHDL-export.md) guides explain how to check HDL syntax.
