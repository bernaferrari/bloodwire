# Bitloom 0.4 validation

The checks below use original designs and the earlier MIT project’s exchange conventions. They measure Bitloom against these examples and expected results. There is no independent inventory of every feature or file variant in other editors.

| Workflow | What to try | Boundary |
| --- | --- | --- |
| Native toolbar | Check the editor and live chip view at 970 × 610 and drag through the toolbar breakpoints | The macOS window reserves the leading 100 points for the system controls. The offscreen renderer checks the reserved space and omits the controls themselves. |
| Navigation | Zoom to a selection, pan in the overview, search commands and open a context menu | The overview samples component positions on sheets with over 2,048 parts. |
| Wire editing | Move a vertical run, add bends to a straight wire and reopen the saved design. Move an obstacle and undo it | Manual routes support up to 12 points. The drawing cache keeps the active sheet’s geometry for sheets of 48 wires or more. |
| Schematic editing | Drag a wire into space, add an output, insert a gate on that branch and undo each step | The router searches a bounded set of detours around parts. A blocked pin or a dense layout can require a manual bend. Crossings alone never join signals. |
| Clipboard | Copy a nested chip into a project with conflicting names, move the group and undo it | Text clipboard data includes all referenced definitions. The [transfer guide](Transfer.md) explains limits and fallback behavior. |
| Signal explanation | Follow the two half adders of the full adder separately. Locate a driver inside an instance | The [debugger](Signals.md) explains the current pin values. A register can reflect inputs from an earlier tick. |
| Rewind | Run the CPU, step back, replay a write and stop at a breakpoint | [Saved history](Rewind.md) spans up to 128 ticks or 131,072 changes. A new input or design edit clears it. |
| Signal inspection | Select an output branch, jump to another connected pin and add a watch. Compare two samples on the CPU trace | Selection follows named tunnels on one sheet. Trace keeps the last 128 settled samples. |
| Bus editing | Type a negative word, invert one bit and compare signed and unsigned readouts | Inputs update the live state. Editing a constant creates a project revision. Both accept words up to 64 bits. |
| Files | Reopen a recent design, cancel a save, check recovery after a malformed snapshot | Two shared snapshots cover projects. Save HDL drafts separately. See [Files](Files.md). |
| Hierarchy | Inspect the two chips in Full adder, toggle parent inputs, then draw a shared symbol | The live view is for inspection. Edit the shared definition to change its logic. Symbol artwork uses line segments with automatic pin placement. |
| Simulation | Give two clocks different periods, run Tiny CPU, watch one pin and break on a known word | Ideal digital signals, up to 64 bits. The separate gate timing view models transport delays on acyclic combinational paths. |
| Analysis | Feed a saved CSV back to the vector checker. Build a two-output adder with don't-care cells | Exhaustive tables have a 12-input-bit ceiling and work limits. The builder handles five inputs and four outputs. Karnaugh maps handle up to six inputs. |
| Peripherals | Connect the terminal to a byte-wide port. Edit the Uppercase ROM. Inspect Memory bench after a write | The keyboard sends ASCII. Trace history and terminal buffers are session state. |
| Interchange | Export and reopen each bundled design. Compare native JSON before and after loading | XML round trips tested within Bitloom. Some devices expand into smaller parts. External compatibility remains unverified. |
| HDL | Check the editor samples and inspect generated gates. Analyze emitted Verilog and VHDL with separate compilers | Import supports combinational subsets. Export includes sequential logic and hierarchy. The complete output language cannot be read back into gates. |
| Hardware | Generate board constraints, synthesize designs and check resources | Two board presets. Programming, hardware measurements and timing sign-off require separate tools and physical devices. |

## Repeating the checks

Run `blood test`, `pnpm lint` and `pnpm zip:mac`. The tests exercise the native scene and input handling, desktop file-dialog adapters in memory, simulation, logic generation and exchange. For a visual check, render the same example at both window sizes.

```sh
./out/Bitloom --mac-layout --compact --render editor.png
./out/Bitloom --example 0 --view 'Explain signal' --render explain.png
./out/Bitloom --example 8 --view Overview --compact --render overview.png
./out/Bitloom --example 1 --view Live --render live.png
./out/Bitloom --example 1 --view Live --compact --render compact.png
./out/Bitloom --example 0 --view 'Gate timing' --render timing.png
./out/Bitloom --example 0 --view VHDL --render source.png
./out/Bitloom --example 0 --view Signal --compact --render signal.png
./out/Bitloom --example 0 --view 'Quick add' --compact --render insert.png
./out/Bitloom --example 2 --view Part --compact --render bus.png
./out/Bitloom --example 8 --view Cursors --render comparison.png
```

The [engine benchmarks](Engine.md#measuring-the-engine) measure simulation and graph construction separately from drawing. The [FPGA guide](FPGA.md) lists the work completed with external synthesis tools. The [exchange](Exchange.md) and [VHDL](VHDL-export.md) guides explain how to check HDL syntax.
