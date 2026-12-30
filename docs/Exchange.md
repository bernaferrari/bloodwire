# Moving a circuit between editors

Use **Save** for work you will edit again. **Open project or import** reads native Bloodwire files, individual web projects, circuit XML, Verilog, VHDL and PLA files within the limits below. Keep the source file until you have checked the imported design. A failed import returns no partial circuit.

| Format | What travels with it |
| --- | --- |
| `.bloodwire` | The native JSON design, including every sheet, shared chip artwork, title and color, chip instance, port, wire bend, label, width, initial value and memory image |
| `.forge.json` | Read-only migration of supported projects from the Bitloom web editor |
| `.circ` | Interchange of supported schematic components, labels and electrical connections |
| `.v`, `.sv` | [Combinational source import](HDL.md) and hierarchical Verilog-2005 export |
| `.vhd`, `.vhdl` | [Single-entity VHDL input](VHDL.md) and [hierarchical VHDL-2008 export](VHDL-export.md) |
| `.pla` | [Import a binary logic cover](PLA.md) with shared gates |

## Native projects

The first sheet is the entry circuit. Chip references use zero-based sheet indices. Each wire names a source part, source pin, destination part and destination slot, all zero-based. Input and Output parts determine chip interfaces in creation order. Reordering a JSON array by hand can change references.

Save records the design. Clock history, live RAM writes, transient register values, viewport and undo history belong to the running session. To reproduce a startup state, set the component value or memory image in the editor before saving.

The reader accepts version 1 and files up to 16 MiB. It checks sheet and component limits, coordinates, rotations, bus widths, memory capacity, chip references and wire endpoints before opening a document. It rejects recursive chip definitions and limits the expanded size of repeated chips. An unfinished native design can retain disconnected pins and wire-width faults for repair.

## Reusing a circuit as a chip

In **Project → Import chip**, choose a design file. If it has several circuits, pick one. Bloodwire copies only that circuit and the chip definitions it uses. Matching names get a numeric suffix, and multiple instances keep sharing the same local definition. The original file stays independent. When a circuit has displays but no Output pins, the picker offers display taps that expose the same signals alongside the existing displays.

Click on the canvas to place the new chip. Press Escape instead to keep it in the library for later. Importing and placing are separate undo steps. Undoing an import removes all the definitions added in that step.

## Importing an existing web project

In the web editor, download a single project as JSON. Open the file here and save the imported copy as a native project.

The importer follows saved part IDs, including the IDs of input and output pins inside nested chips. Short chip glyphs, matching accent colors, text notes and simple vertical wire bends are retained. Named sends and receives become tunnels. Input bubbles become NOT gates. Named bus fields become editable slices. The importer also handles sign and zero extension, arithmetic right shifts, logical shifts and rotates, word arithmetic, splitters and joins, tri-state buffers, selectors with two to eight channels, encoders and decoders with up to sixteen lines, storage, RAM and ROM.

Some components expand to several parts. The seven separate segment signals become one bus. The second D flip-flop output gets an inverter. A counter's maximum output uses a comparator. A register or counter enable uses a feedback multiplexer so the clock keeps running when the value is held. Unsupported controls such as a changing asynchronous clear stop migration.

The browser editor’s artwork, pin grouping, complex routes, undo history, activity progress, classroom records and machine-specific tools are outside this format. A backup containing several projects or a grading submission is different from a single-project download.

## Circuit XML

The translator uses the MIT web project's exchange conventions. Blood's XML scanner reads the document locally. File-space terminals, wire endpoints and named tunnels determine connectivity before the editor redraws the circuit. A T-junction connects. A crossing without a contact or endpoint stays separate. Export generates named tunnels per driver, which keeps connections independent of the destination editor's wire routing. Input positions and annotations can shift to fit the target grid.

Supported appearances include classic pin-based chips, input and output pins, switches represented by input pins, constants, clocks, lamps, probes, four-bit hex digits, text, basic gates, buffers, selectors with two, four or eight channels, adders, signed and unsigned comparators and selected storage and memory configurations with rising or falling clock edges. The reader accepts input bubbles, register and counter enables, enabled multiplexers, one-bit-per-branch splitters with reordered branches, joins, bounded hexadecimal ROM images and repeated words such as `4*ff`.

Export can build equivalent editable circuits from simpler parts. The editor reports these transformations.

| Native part | XML representation |
| --- | --- |
| Pixel matrix | A splitter and an 8 × 8 LED bank, with bit zero at top left |
| RGB or seven-segment display | A separate labeled LED for each channel or segment |
| 2–32-way multiplexers and demultiplexers | Two-, four- and eight-way parts travel directly. Other sizes use binary selector trees or address comparisons. Unused selector codes produce zero. |
| Decoder and priority encoder | A decoder uses a demultiplexer tied high or one address comparison per lane. Priority encoders use a selector chain and a valid output. |
| Dynamic bit selection | A splitter and selector tree, with unused channels tied low |
| Shifts and rotations | Each stage selects a fixed wiring permutation. The barrel shifter uses a final selector to choose logical left or right, arithmetic right, or rotation in either direction. |
| Negation and subtraction | Inverters and an adder. Subtraction preserves borrow in and borrow out. |
| Population count | One adder increment per bit. The result includes enough bits to count a full word of ones. |
| Gates with 9–32 inputs | Groups of up to eight inputs and a final gate, with output inversion applied once |
| T and JK flip-flops, serial shift registers | Zero-initialized registers with feedback logic. The shift register keeps its separate serial output. |
| Controlled buffer, controlled inverter, NMOS, PMOS and CMOS | A selector and logic gates when every destination applies the same pull-up or pull-down. A bare or shared high-impedance bus is unsupported. |
| Initialized RAM | Zeroed RAM with a ROM containing the initial values. XOR gates apply the address-specific mask before writing and after reading. |
| Reversal, extension, slicing and parity | Splitters, joins, constants and logic gates |

The imported circuit retains the expanded parts. Switch levels and running state reset. XML clocks must start low with one step per level and zero phase. The generated logic targets known binary inputs. Unknown values, high impedance and propagation delays may behave differently after expansion. Custom chip faces, active-low lamps, grouped splitter branches, multiple drivers and unsupported control pins can block exchange. Keep the native file for a complete copy.

The Blood tests export all fifteen bundled examples and reopen them in Bloodwire. They check the light chaser, LED banks and RAM with live signals. These checks cover this adapter only. Verify the design and the supported word widths in the destination editor before relying on it.

## Working with Verilog

The first sheet emits module `top`. Other modules use names such as `chip_1`. Port names begin with the part index, followed by a sanitized label when present. This keeps duplicate labels, reserved words and punctuation from colliding. Top-level buttons and inputs are input ports. Output pins, probes and displays expose their raw words as output ports. Child modules expose the same Input and Output boundary as the native chips. A button inside a chip keeps its configured value.

When a project contains a clock, every generated module shares the same one-bit `tick` input. Initialize it to zero. The project determines the testbench protocol.

- If all clocks spend one step high and one step low, toggle `tick` once per simulator step. A clock that starts high because of its phase or initial level uses the inverted signal.
- If any clock spends more than one step at either level, drive a complete low–high–low pulse per simulator step. Each rising edge of `tick` advances **every** clock, including nested chips and clocks with default settings. Each clock has its own phase counter. For example, a clock with two low steps, one high step and zero phase starts low, goes high on pulse two and returns low on pulse three. The generated file includes a comment identifying this protocol.

Registers update on positive edges of their local clock using nonblocking assignments. State initialization and high-impedance tests depend on the target simulator. Review reset behavior, timing and device support before synthesis.

For a quick syntax check with Icarus Verilog installed, export **Full adder** to `adder.v` and run the following command.

```sh
iverilog -g2005 -Wall -s top -tnull adder.v
```

A functional check should exercise all eight input combinations. With A, B and Cin held high, Sum and Cout should both be 1. The native I/O suite runs with `blood test tests/io_tests.blood tests/io_lower_tests.blood` and covers invalid input, legacy project migration, XML geometry, bus ordering, memory images, stable round trips and HDL generation.
