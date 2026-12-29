# Moving a circuit between editors

Use **Save** for work you will edit again. **Open project or import** reads native Bitloom files, individual web projects and a supported subset of circuit XML. Keep the source file until you have checked the imported design. A failed import returns no partial circuit.

| Format | What travels with it |
| --- | --- |
| `.bitloom` | The native JSON design, including every sheet, shared chip title and color, chip instance, port, wire bend, label, width, initial value and memory image |
| `.forge.json` | Read-only migration of supported projects from the Bitloom web editor |
| `.circ` | Interchange of supported schematic components, labels and electrical connections |
| `.v` | A hierarchical Verilog-2005 simulation model with named module ports |

## Native projects

The first sheet is the entry circuit. Chip references use zero-based sheet indices. Each wire names a source part, source pin, destination part and destination slot, all zero-based. Input and Output parts determine chip interfaces in creation order. Reordering a JSON array by hand can change references.

Save records the design. Clock history, live RAM writes, transient register values, viewport and undo history belong to the running session. To reproduce a startup state, set the component value or memory image in the editor before saving.

The reader accepts version 1 and files up to 16 MiB. It checks sheet and component limits, coordinates, rotations, bus widths, memory capacity, chip references and wire endpoints before opening a document. It rejects recursive chip definitions and limits the expanded size of repeated chips. An unfinished native design can retain disconnected pins and wire-width faults for repair.

## Importing an existing web project

In the web editor, download a single project as JSON. Open the file here and save the imported copy as a native project.

The importer follows saved part IDs, including the IDs of input and output pins inside nested chips. Gate input bubbles become separate NOT gates. Text notes become annotations. Named sends and receives become tunnels. The importer handles basic I/O and logic, buses, tri-state buffers, two-way selectors, small encoders and decoders, common arithmetic, logical shifts and rotates, simple storage, RAM and ROM. It rejects unsupported components and wired terminals such as a register clear or the inverted D flip-flop output.

The browser editor’s artwork, pin grouping, manual routes, undo history, activity progress, classroom records and machine-specific tools are outside this format. A backup containing several projects or a grading submission is different from a single-project download.

## Circuit XML

The translator uses the MIT web project's exchange conventions. Blood's XML scanner reads the document locally. File-space terminals, wire endpoints and named tunnels determine connectivity before the editor redraws the circuit. A T-junction connects. A crossing without a contact or endpoint stays separate. Export generates named tunnels per driver, which keeps connections independent of the destination editor's wire routing. Input positions and annotations can shift to fit the target grid.

Supported appearances include classic pin-based chips, input and output pins, switches represented by input pins, constants, clocks, lamps, probes, text, basic gates, buffers, two-way selectors, one-bit-per-branch splitters and joins, adders, unsigned comparators, and selected rising-edge storage and memory configurations. The reader accepts bounded hexadecimal ROM images and repeated words such as `4*ff`.

These files carry the schematic. Switch levels and running state reset. Display-specific devices, custom chip faces, active-low lamps, signed comparators, nonstandard splitter mappings, multiple drivers, initialized RAM export and many optional control pins are outside the supported subset. Unsupported modes can block import or export. Inspect the reported reason and keep the native file for a complete copy. A .circ round trip through this adapter does not establish compatibility with every editor version.

## Working with Verilog

The first sheet emits module `top`. Other modules use names such as `chip_1`. Port names begin with the part index, followed by a sanitized label when present. This keeps duplicate labels, reserved words and punctuation from colliding. Top-level buttons and inputs are input ports. Output pins, probes and displays expose their raw words as output ports. Child modules expose the same Input and Output boundary as the native chips. A button inside a chip keeps its configured value.

When the project uses a clock, the generated modules share an external one-bit `tick` input. Start it at zero and alternate levels once per simulator step. A clock with a high initial level inverts that input. Registers update on positive edges using nonblocking assignments. State initialization and high-impedance tests depend on the target simulator. Review reset behavior, timing and device support before synthesis.

For a quick syntax check with Icarus Verilog installed, export **Full adder** to `adder.v` and run the following command.

```sh
iverilog -g2005 -Wall -s top -tnull adder.v
```

A functional check should exercise all eight input combinations. With A, B and Cin held high, Sum and Cout should both be 1. The native I/O suite runs with `blood test io_tests.blood` and covers invalid input, legacy project migration, XML geometry, bus ordering, memory images, stable round trips and HDL generation.
