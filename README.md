# Bloodwire

Bloodwire is a native digital circuit editor and simulator for Apple silicon Macs, written in [Blood](https://github.com/anomalyco/blood). Wire gates on a canvas, turn a truth table into a chip, or step through a CPU one clock edge at a time.

[Build on macOS](#build-on-macos) · [Editor guide](docs/Editor.md) · [Screenshot gallery](docs/Gallery.md) · [Command line](docs/CLI.md) · [Benchmarks](#simulation-benchmarks)

![Bloodwire’s half adder with A high and B low. The red wire lights Sum and the truth table highlights the matching row.](docs/images/editor.png)

**Try the first circuit.** Click **B** to turn both inputs on. Sum goes dark and Carry lights up. Read Carry followed by Sum and you get `10`, binary for two. Click **Play all rows** to see all four input combinations.

## Build on macOS

Use macOS 15 or later, Clang 16 or later and the [Blood launcher](https://github.com/anomalyco/blood). From the repository root, run

```sh
blood toolchain install 0.0.26
blood pkg fetch
blood run
```

For a Finder app, run `pnpm build:mac` and open `out/Bloodwire.app`. The build uses a local ad hoc signature and has no notarization. Save designs as `.bloodwire` files with **⌘S**.

## Explore the examples

Open **Examples** and highlight **Pixel heart**. Press **Space** to step through four frames stored in a ROM, then **Return** to open the circuit. The [lab notes](docs/Examples.md) give you an experiment for each of the 15 examples.

| Preview a circuit before opening it | Choose a waveform under **Project → Color theme** |
| --- | --- |
| ![Pixel heart preview with a clock, counter, ROM and LED matrix](docs/images/examples.png) | ![Theme picker with Blood, Ocean, Mint, Violet and Copper waveforms](docs/images/themes.png) |

Blood is the default red theme. The editor remembers your choice across projects.

## Follow a signal

Click the wire from **A** to **XOR**. The inspector lists both gates that read A. Select **Sum** and press **E** to [trace its value](docs/Signals.md) back through XOR to the inputs.

| One input drives two gates | Why Sum is high |
| --- | --- |
| ![The selected branch to XOR is gold and the other branch to AND is mint](docs/images/network.png) | ![Explain signal shows the XOR calculation for Sum and links to its driver](docs/images/explain.png) |

## Turn a table into a chip

Choose **Project → Build from truth table** and edit the output bits. Bloodwire simplifies the expressions and lays out the gates on a new sheet. Press **⌘G** to package a selection as a reusable chip. In **Full adder**, two instances of the same half adder work together.

| Edit the full adder’s eight input combinations | Customize a chip’s symbol and color |
| --- | --- |
| ![Truth table builder with three inputs, two outputs and simplified expressions](docs/images/builder.png) | ![Half adder chip with A and B inputs and Sum and Carry outputs](docs/images/chip.png) |

## Rewind Tiny CPU

Open **Tiny CPU** and press **S** to advance one tick. The **Run** clock drives the program counter and the two **CLK** labels carry the same pulse. The **ACC** labels feed the register value back into the next calculation. After four rising edges the display reads `F`. The next instruction XORs it with `F` and clears it to zero.

![Tiny CPU after sixteen clock transitions with the program counter, operand and accumulator waveforms beside the circuit](docs/images/trace.png)

Press **⇧S** to step back or **Shift-click** a waveform to restore that sample. Pin two samples to compare values, then [replay from either sample](docs/Rewind.md).

## Diagnose a failure

Press **⌘B** in the half adder. Change the first expected Sum to `1` and run the cases. The [test bench](docs/TestBench.md) flags the mismatch and **Replay case 1** puts the failing inputs on the board. To inspect when each gate changes, open [Gate timing](docs/Timing.md).

| Compare expected and observed values | Follow changes through gates in simulated time |
| --- | --- |
| ![Test bench showing one failed case where Sum was zero instead of one](docs/images/bench.png) | ![Timing diagram with separate lanes for inputs, outputs and gates](docs/images/timing.png) |

## Work with HDL and hardware

The [Verilog](docs/HDL.md) and [VHDL](docs/VHDL.md) importers turn supported combinational logic into editable gates. [FPGA export](docs/FPGA.md) packages Verilog and pin constraints for iCEBreaker or Basys 3. Synthesis and board programming use separate tools.

| Build a three-input voter from VHDL | Map a full adder to switches and LEDs |
| --- | --- |
| ![HDL editor showing a VHDL majority voter](docs/images/vhdl.png) | ![Basys 3 export with three input switches and two output LEDs assigned](docs/images/fpga.png) |

## Simulation benchmarks

On an Apple M2 Max, the native engine at [`1af97ae`](https://github.com/bernaferrari/bloodwire/commit/1af97ae94adc36c989cdb9b27d20f52725be44ae) ran 16,384 clock edges per circuit. All 1,130,565 output values matched in each trial.

| Circuit | Native Blood | Logisim-evolution 4.1.0 | Speedup |
| --- | ---: | ---: | ---: |
| Tiny CPU | 1.86 ms | 78.17 ms | 42.1× |
| Pixel heart | 19.22 ms | 332.32 ms | 17.3× |
| Light chaser | 2.12 ms | 30.34 ms | 14.3× |

These historical medians cover simulation only. Results varied across runs on a shared machine. See the [measurements and film source](promo/README.md) for trial ranges and the [engine guide](docs/Engine.md) for local benchmarks.

## Working on Bloodwire

The [editor and simulator](src/), [tests](tests/) and [benchmarks](benches/) share one Blood package. Start at [main.blood](src/main.blood). The [macOS icon](macos/icon/) and [film](promo/film/) are separate Blood packages.

```sh
blood test
pnpm lint
pnpm build
./out/Bloodwire --check --example 8
./out/Bloodwire --trace 16 --example 8
```

Run `pnpm screenshots` to rebuild the editor and refresh the [gallery](docs/Gallery.md). See [validation](docs/Validation.md) for the test scope and known limits.

[Shortcuts](docs/Editor.md#build-on-the-grid) · [Files and recovery](docs/Files.md) · [Supported formats](docs/Exchange.md) · [Memory editor](docs/Memory.md) · [Command-line reference](docs/CLI.md)

## License

Bloodwire is a separate native implementation informed by the MIT-licensed [Bitloom](https://github.com/bernaferrari/bitloom) project. See the [MIT license](LICENSE) and [Blood notices](notices/blood/THIRD-PARTY-NOTICES.md).
