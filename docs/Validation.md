# Bitloom 0.2 validation

The checks below use original designs and the earlier MIT project’s exchange conventions. They measure Bitloom against these examples and expected results. There is no independent inventory of every feature or file variant in other editors.

| Workflow | What to try | Boundary |
| --- | --- | --- |
| Schematic editing | Search with ⌘F, branch an input from a wire, align a selection, press T to arrange, undo once | Orthogonal paths use an adjustable bend. Routing around unrelated components can need manual edits. Ambiguous crossings do not join nets. |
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
./out/Bitloom --example 1 --view Live --render live.png
./out/Bitloom --example 1 --view Live --compact --render compact.png
./out/Bitloom --example 0 --view 'Gate timing' --render timing.png
./out/Bitloom --example 0 --view VHDL --render source.png
```

The [engine benchmarks](Engine.md#measuring-the-engine) measure simulation and graph construction separately from drawing. The [FPGA guide](FPGA.md) lists the work completed with external synthesis tools. The [exchange](Exchange.md) and [VHDL](VHDL-export.md) guides explain how to check HDL syntax.
