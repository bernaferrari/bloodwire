# Bitloom lab notes

Start with **Half adder**. Turn on both A and B. Sum goes dark and Carry lights up. Read Carry first and Sum second to get `10`, the binary representation of two. Try all four rows of the truth table to see why an XOR gate alone cannot add two bits.

## Twelve circuits to take apart

| Example | Try this | What to look for |
| --- | --- | --- |
| Half adder | Switch between `01` and `11`. | Sum reports odd parity. Carry reports two high inputs. |
| Full adder | Set A, B and Cin high. Open the Half adder sheet. | Two instances of one chip produce a sum of three, or `11`. Changing the definition changes both instances. |
| Four-bit ALU | Start with A = 5 and B = 3. Toggle Use XOR. | The display changes from 8 to 6. Carry always monitors the adder, independently of the selector. |
| One-bit memory | Turn Set off. Pulse Reset on and off. | Q stays high after Set goes low. It stays low after Reset goes low. Keep the two switches from going high together. |
| Light chaser | Run the clock. | A two-bit counter selects one of four lamps. |
| Pixel heart | Step the clock through eight transitions. | Four 64-bit words in ROM draw a heartbeat. Bits 0 to 7 form the top row, starting on the left. |
| Color wheel | Watch the lamp for eight rising clock edges. | Bits 0, 1 and 2 control red, green and blue. A value of 3 mixes red and green. |
| Memory bench | Set Write high with Address = 0 and Data = 7. Step until Pulse rises. Turn Write off. | The display changes from A to 7. Address 1 still holds B. |
| Tiny CPU | Follow PC and ACC through sixteen clock transitions. | Eight instructions run in a loop. The register captures the ALU result on the same edge that advances the program counter. |
| Rolling die | Pause the clock, then step twice. | A lookup table advances through six faces. The sequence repeats deterministically. |
| Parity check | Compare Word = 7 with Word = 15. | Three set bits give odd parity. Four set bits give even parity. |
| Majority vote | Toggle any two inputs high. | Each pair feeds one AND gate. A three-input OR combines the votes. |

A clock step changes the clock level once. Every two steps include one rising edge. The memory and display examples use rising edges, so a single step can leave the output unchanged.

### Reprogram Tiny CPU

The **Operand** and **Use XOR** ROMs share the three-bit address from PC. A zero in Use XOR selects addition modulo 16. A one selects bitwise XOR. Both operations combine the current accumulator with the four-bit operand.

| PC | Operation | Operand | ACC after the edge |
| --- | --- | --- | --- |
| 0 | Add | 1 | 1 |
| 1 | Add | 2 | 3 |
| 2 | Add | 4 | 7 |
| 3 | Add | 8 | F |
| 4 | XOR | F | 0 |
| 5 | Add | 5 | 5 |
| 6 | XOR | A | F |
| 7 | XOR | F | 0 |

Try changing the operand at address 0 to two. After the fourth rising edge the adder wraps to zero. Follow the **ACC** tunnels to find how the next instruction gets its first operand.

## Build gates from a truth table

Open **Project → Build from truth table**. In Half adder, the starting column is Sum. Click `11` to make the output high whenever either input is high. The preview reduces to `A | B`. Press Enter or **Build circuit** to create a new sheet. Undo removes that sheet and returns to the original.

For a majority voter, select three inputs, click **Clear**, then turn on `011`, `101`, `110` and `111`. The resulting circuit shares signals and combines three pairs of votes with a single OR gate.

- The builder copies the first output when the source has one to five single-bit inputs and a fully known single-bit first output. Otherwise it starts with two inputs and a low output.
- Inputs are named A through E in table order, with A on the left. Adding an input duplicates each row for both new values. Removing it keeps the rows where it was zero.
- **Invert** flips every output. **Use current** reloads the source column. Escape discards edits.
- The reduced expression uses a sum of products. The generated sheet retains all chosen inputs, including any that never affect Y. A constant function connects Y to power or ground.

## Build gates from a formula

Enter a single Boolean expression. The output name defaults to `Y`. Each identifier becomes one input, even if it appears in more than one place. Identical terms with the same operand order share a gate.

```text
Lamp = (Door | Window) & !Armed
Vote = (A & B) | (B & C) | (A & C)
Different = A ^ B
```

| Precedence, highest first | Accepted notation |
| --- | --- |
| Invert | `!A`, `~A`, `A'`, `¬A`, `NOT A` |
| AND | `&`, `*`, `·`, `∧`, `AND` |
| XOR | `^`, `⊕`, `XOR` |
| OR | `\|`, `+`, `∨`, `OR` |

Use parentheses to group terms. The four operator words also work in lowercase. Names start with an ASCII letter or underscore and may include digits. Constants are `0` and `1`. Use an explicit operator between terms. The parser accepts up to 2,048 bytes and 256 tokens, with a depth limit of 48.

Truth tables enumerate at most eight input bits. Each bus gets one column and the first input changes slowest. Memory, feedback and clocks need a trace or a sequence of test vectors. Boolean reduction covers up to six single-bit inputs. It prefers essential terms and then combines remaining rows greedily, so it can produce more than the minimum possible number of gates.

## Test vectors

Use the exact labels of the input pins, buttons, clocks, output pins, probes or displays in the current sheet. Put their names on the first line, followed by one test per line. Keep pin names unique. Separate fields with spaces, tabs or commas. CSV accepts quoted labels containing spaces or commas. For unlabeled pins, use the names in the exported truth table.

Run these four rows against **Half adder**. You should see four passing rows and eight checks.

```text
A B Sum Carry
0 0 0 0
0 1 1 0
1 0 1 0
1 1 0 1
```

The equivalent compact form uses one character per column. Put inputs first and outputs last. The arrow is a visual separator. The header determines which columns drive the circuit.

```text
# Half adder
A B Sum Carry
00 -> 00
01 -> 10
10 -> 10
11 -> 01
```

- Write unsigned values in decimal, hexadecimal (`0xF`) or binary (`0b1111`). An underscore can separate digits. The value must fit the pin width.
- Use `-`, `?` or `*` to keep an input at its previous value or skip a check. On outputs, `X` checks for an unknown value, `Z` checks for a floating pin and `E` checks for a fault.
- Blank lines and lines starting with `#` or `//` are ignored. Keep each record on one line. Files may contain up to 4,096 rows, 256 columns and 1 MiB of text.
- Each run starts from a fresh simulation of the project. Rows share state and apply all input changes together. Omitted inputs keep their project values. A test leaves the live circuit unchanged.
- The report includes a row count and the first eight mismatches. Line numbers include header and comment lines. Exported truth tables can be used directly as CSV tests. Spreadsheet-sensitive header names receive a leading apostrophe on export. Preserve it when editing the CSV.

For **Memory bench**, run the following sequence. The first two rows write 15 to address 0. The third reads address 1 and the fourth confirms address 0 retained the write.

```csv
Address,Data,Write,Pulse,Read
0,0xF,1,0,10
*,-,-,1,15
1,0b10,0,0,11
0,0,0,1,15
```

## Share a snapshot

Choose **Export schematic** to save the active sheet as a standalone SVG. It captures the current signal levels and clock tick, including any components outside the viewport. Wider strokes show buses. Hover a pin in an SVG viewer that supports tooltips to see the pin name, width and value.

Save a native project for further editing. The native format retains the layout, chip definitions and ROM contents of all twelve examples. Half adder, Full adder, One-bit memory, Parity check and Majority vote also pass the app’s own `.circ` export and reimport tests. That format redraws connections and starts inputs at zero. Other examples use displays, a decoder or initialized memory that the exporter flags as unsupported.

## Read a Karnaugh map

Open **Majority vote** and select **Map**. Turn A and B on, with C off. The orange outline marks minterm `m6`, the assignment `110`. The two highlighted cells in that group differ only in C. Changing C leaves the output high, so the product for the pair is `A · B`.

Click another cell to drive the inputs. Select a high cell to highlight one of its largest valid groups. Cells at opposite edges can be neighbors. Each axis uses Gray order (`00`, `01`, `11`, `10`) so adjacent positions change one bit at a time. Click the equation beneath a map to compare the original expression with its reduced sum of products.

The map takes two to six single-bit inputs. With five or six inputs, the leading input bits select stacked four-by-four maps. Each output needs one bit. The panel displays up to 16 outputs or 192 cells, whichever comes first. Unknown and floating cells remain visible but do not contribute to high groups.

## Inspect a trace

Open **Tiny CPU**, select **Trace**, and step the clock. Read each single-bit signal as a square wave. A bus shows the hexadecimal word between transitions. Orange marks changes, and the value at the right of each name is the last value in the visible window. Click the signal to inspect the component. Use the arrows to move through earlier and later samples. Browsing pauses playback. New events return the view to the latest sample.

Each sample records a settled circuit state. Manual changes and clock steps each add samples, regardless of how long you wait between them. Editing the circuit or switching sheets starts a new history. The trace retains the last 128 samples of the first 128 parts. Each component contributes its first output, or its observed input for displays and output pins. Add a probe to show another output.

**Save VCD** writes the retained history, including samples outside the visible window. Sample numbers start at zero in the exported window. One synthetic nanosecond separates successive samples so a waveform viewer can display them. Those intervals carry no physical timing information. Faults export as `x`, floating signals as `z`, and partly unknown words preserve the unknown bit positions.
