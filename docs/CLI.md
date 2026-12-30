# Bloodwire at the command line

From the repository root, run `pnpm build`. The examples below use the resulting `./out/Bloodwire` binary. Run `./out/Bloodwire --help` for a short command guide or `./out/Bloodwire --examples` for the numbered circuit list.

## Pick an editor theme

Use `--theme` with Blood, Ocean, Mint, Violet or Copper. Names are case-insensitive. This launch option leaves the saved preference alone. Without an override, the desktop loads the saved theme and headless renders use Blood for consistent screenshots.

```sh
./out/Bloodwire --theme Ocean --example 8
./out/Bloodwire --theme Mint --example 8 --view Trace --render trace.png
./out/Bloodwire --compact --theme Violet --view "Color theme" --render picker.png
```

## Make a chip and test it

Build a majority voter from a formula and print all eight input combinations. The expression is quoted so the shell passes the logic operators through unchanged.

```sh
./out/Bloodwire --convert --formula 'Vote = A & B | B & C | A & C' > vote.bloodwire
./out/Bloodwire --truth vote.bloodwire
./out/Bloodwire --check vote.bloodwire
./out/Bloodwire --svg vote.bloodwire > vote.svg
```

Try an independent test vector. The final row deliberately sets two inputs high, which should turn the output on.

```sh
printf 'A B C Vote\n0 0 0 0\n0 1 0 0\n0 1 1 1\n' | ./out/Bloodwire --vectors - vote.bloodwire
```

To check a later edit against a known result, save the original truth table. Make your changes in the editor and replay that table against the new version.

```sh
./out/Bloodwire --truth vote.bloodwire > expected.csv
./out/Bloodwire vote.bloodwire
./out/Bloodwire --vectors expected.csv vote.bloodwire
```

## Choose a source and a sheet

Supply one project path, `--example N`, `--formula '…'` or `-` for a project on standard input. The reader accepts native files, individual Forge web projects, supported circuit XML, [Verilog](HDL.md), [VHDL](VHDL.md) and [PLA covers](PLA.md). Use `--` before a path beginning with a dash. For vector checks, only one of the two inputs can come from stdin. Project files may contain up to 16 MiB and vector files up to 1 MiB of UTF-8 text.

Use `--sheet` with a zero-based index or exact, unique name. For example, Full adder uses two instances of Half adder. These commands inspect the shared definition and then export a standalone copy.

```sh
./out/Bloodwire --truth --example 1 --sheet 'Half adder'
./out/Bloodwire --convert --example 1 --sheet 1 > half.bloodwire
```

| Action | Result |
| --- | --- |
| `--check` | Check all sheets or the selected sheet. Report undriven required inputs, initial simulation faults and structural errors. Unknown values and floating tri-state signals can be intentional. |
| `--truth` | CSV for up to twelve combinational input bits, with the first input varying slowest. |
| `--trace N` | CSV for step zero plus N simulator ticks, up to 4,096. The columns follow inputs, clocks, outputs and displays in part order. |
| `--vectors FILE` | Replay rows in sequence. Report the number of passing rows, checks and up to eight mismatches. |
| `--svg` | Draw the selected sheet in its initial state. |
| `--convert` | Emit a native JSON project. |
| `--verilog` | Emit Verilog-2005 with `top` as entry module. |
| `--vhdl` | Emit VHDL-2008 with `top` as the entry entity. |
| `--to-circ` | Emit circuit XML for the supported exchange subset. |
| `--fpga BOARD` | Emit a binary ZIP for `basys3` or `icebreaker`. Always redirect it to a file. |

Truth tables, traces, vectors and drawings use the first sheet by default. Native, Verilog, VHDL and XML project exports retain every sheet by default. FPGA export always selects the active sheet and its dependencies. Selecting a sheet makes it the root and includes only the chip definitions it uses, recursively.

For a clocked example, trace the CPU through eight rising edges. Two steps make one clock cycle.

```sh
./out/Bloodwire --trace 16 --example 8 > cpu.csv
./out/Bloodwire --verilog --example 8 > cpu.v
./out/Bloodwire --vhdl --example 1 > adder.vhd
./out/Bloodwire --to-circ --example 1 > full.circ
./out/Bloodwire --convert full.circ > full.bloodwire
./out/Bloodwire --fpga icebreaker --example 1 > adder-ice.zip
./out/Bloodwire --convert example.v > gates.bloodwire
./out/Bloodwire --truth adder.pla > adder.csv
```

## Automation

The result goes to stdout. Import warnings and diagnostics go to stderr. Redirect to a **different file** from the input because the shell truncates a destination before opening the source. Exit status 0 means success. Status 1 reports a failed circuit check or test vector. Status 2 indicates a command, file, analysis or export error.

Read [the lab notes](Examples.md) for vector syntax and [the exchange guide](Exchange.md) for compatibility limits.
