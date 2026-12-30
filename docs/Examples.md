# Bloodwire lab notes

Start with **Half adder**. Turn on both A and B. Sum goes dark and Carry lights up. Read Carry first and Sum second to get `10`, the binary representation of two. Try all four rows of the truth table to see why an XOR gate alone cannot add two bits.

## Fifteen circuits to take apart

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
| Tiny CPU | Follow the program counter (PC) and accumulator (ACC) through sixteen clock transitions. | Eight instructions run in a loop. The register captures the ALU result on the same edge that advances the program counter. |
| Rolling die | Pause the clock, then step twice. | A lookup table advances through six faces. The sequence repeats deterministically. |
| Parity check | Compare Word = 7 with Word = 15. | Three set bits give odd parity. Four set bits give even parity. |
| Majority vote | Toggle any two inputs high. | Each pair feeds one AND gate. A three-input OR combines the votes. |
| Temperature alarm | Compare D and 2, then switch the comparator to unsigned. | Signed D is −3, below 2. Unsigned D is 13, above 2. |
| Both clock edges | Press S twice. | The upper counter advances on the first step. The lower one advances on the second. |
| Parity monitor | Flip **Parity bit**, then try changing **Data**. | With **Enabled** on, **Error** lights when the parity bit differs from the XOR of the four data bits. The two control wires pass underneath all four data lines. |

The example clocks change level once per step. Two steps cover one rising edge and one falling edge. Select the clock to set low and high durations or an initial phase. Select a register, counter or RAM to change which [clock edge](Engine.md) it responds to.

### Reprogram Tiny CPU

The **accumulator** is the four-bit register labeled **ACC** between the ALU and the display. It holds the result of the last instruction. The two other boxes marked **ACC** are a pair of tunnels. Together they route the register output back to the adder and XOR gate.

```mermaid
flowchart LR
    ROM["Operand"] --> ALU["Add or XOR"]
    ALU -->|Next result| ACC["ACC register"]
    CLK["Run clock"] -->|Rising edge| ACC
    ACC --> HEX["Value display"]
    ACC -->|Stored result via ACC tunnels| ALU
```

Try pausing after six ticks. The display reads `7` and the next operand is `8`. The adder has already computed `F`, but the register still holds `7`. Press **S** once. On that rising edge the register stores `F` and the display updates.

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

Try changing the operand at address 0 to two. After the fourth rising edge the adder wraps to zero. Click the wire to **Value** to highlight the feedback path through both **ACC** tunnels.

## Build gates from a truth table

Open **Project → Build from truth table** in Half adder. The first two columns are Sum (`Y0`) and Carry (`Y1`). Click `Y0` in row `11`. Its expression reduces to `A | B` and the Carry column stays unchanged. Press Enter or **Build circuit** to create one sheet with both outputs. Undo returns to the original.

For a majority voter, choose three inputs and one output, click **Clear Y**, then switch on `011`, `101`, `110` and `111`. The generated circuit combines three pairs of votes with a single OR gate.

Try a don’t-care cell with two inputs and one output. Clear the column, switch on `11`, then select **X Don’t care** and click `10`. The expression simplifies from `A & B` to `A`. You have allowed either value at `10`, so the circuit can skip the AND gate. Marking a cell X lets the builder choose a definite 0 or 1. An entirely unconstrained output goes low.

- Choose one to five single-bit inputs and one to four outputs. The builder copies consecutive fully known, one-bit outputs from the source in table order. If the source is incompatible, it starts with two inputs and a low output.
- Click an output heading to inspect its expression. In **0 / 1** mode, click a cell to toggle it or click the input pattern to edit the selected output. **Invert** flips the selected column’s defined bits. **Clear** resets just that column.
- In **X Don’t care** mode, click the same cell again to restore its previous value. Switching to **0 / 1** and clicking an X sets it high.
- Inputs are named A through E, with A on the left. Adding an input duplicates each row for both new values. Removing one keeps the rows where it was zero. Reducing the number of outputs temporarily hides the extra columns and preserves their edits.
- The generated sheet retains the full input interface and shares repeated inverters, products and identical functions. **Use current** reloads the source table. Escape discards edits.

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

Truth tables enumerate at most twelve input bits, subject to the size of the circuit and its results. The table opens on the page containing the live input. Click the target icon to return to it, or click the page number to jump to a zero-based row by decimal, binary or hexadecimal value. Each bus gets one column and the first input changes slowest. Memory, feedback and clocks need a trace or a sequence of test vectors. Boolean reduction covers up to six single-bit inputs. It prefers essential terms and then combines remaining rows greedily, so it can produce more than the minimum possible number of gates.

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

Save a native project for further editing. The native format retains the layout, chip definitions and ROM contents of all fifteen examples. All fifteen also pass the app’s own `.circ` export and reimport tests. That format redraws connections and starts inputs at zero. Some devices become equivalent circuits made from simpler parts. See [File exchange](Exchange.md) for details.

## Read a Karnaugh map

Open **Majority vote** and select **Map**. Turn A and B on, with C off. The gold outline marks minterm `m6`, the assignment `110`. The two highlighted cells in that group differ only in C. Changing C leaves the output high, so the product for the pair is `A · B`.

Click another cell to drive the inputs. Select a high cell to highlight one of its largest valid groups. Cells at opposite edges can be neighbors. Each axis uses Gray order (`00`, `01`, `11`, `10`) so adjacent positions change one bit at a time. Click the equation beneath a map to compare the original expression with its reduced sum of products.

The map takes two to six single-bit inputs. With five or six inputs, the leading input bits select stacked four-by-four maps. Each output needs one bit. The panel displays up to 16 outputs or 192 cells, whichever comes first. Unknown and floating cells remain visible but do not contribute to high groups.

## Inspect a trace

Open **Tiny CPU**, select **Trace** and step the clock several times. Read single-bit signals as square waves and bus words in hexadecimal. Hover over any waveform to inspect the same sample in every lane. The signal name still opens the component inspector. Page arrows show earlier or later samples and pause playback.

### Compare two samples

1. Click a waveform to pin **A** in gold. Playback pauses. The pin button also marks the last visible sample.
2. Hover over another column to preview **B** in blue. Click to hold it. The same two markers appear in every visible lane, including watched chip outputs. Move across a waveform to preview a different B, then move away to restore the pinned pair.
3. The signed sample difference is B minus A. A negative difference means B came earlier. The changed count compares the two endpoints. Each lane shows the two values and counts transitions between them, so a pulse can register two transitions even when the endpoints agree. Bus differences use unsigned endpoint values and a signed decimal difference when space permits.
4. Use the arrows beside A and B to move B one sample at a time. Pin A on one page and B on another to measure across pages. Click B again to remove it or A to clear the pair. The **×** button clears both markers and returns to the newest page.

Each sample records one settled circuit state. Manual changes and clock steps each add samples regardless of how long you wait between them. Editing the circuit or switching sheets starts a new history. The trace retains the latest 128 samples. Sample numbers stay attached to their original events as the history rolls. A pin expires when its event leaves the history. If A expires first, B becomes the new A.

Automatic recording follows the first 128 parts. Each contributes its first output, or its observed input for displays and output pins. For a custom list, select a component, choose a pin and click **Watch**. Pick up to 128 signals anywhere on the sheet. Move an important signal to the top and use [**Set breakpoint…**](Rewind.md) to stop on a known word, a change, or a single-bit edge. Reset keeps these settings. Switching sheets or deleting parts clears the list.

**Save VCD** writes the complete retained history, including samples outside the visible window. Cursor positions do not trim the export. VCD numbers restart at zero at the first retained sample. One synthetic nanosecond separates successive samples for waveform viewers. The spacing carries no physical timing information. Faults export as `x`, floating signals as `z`, and partly unknown words preserve the unknown bit positions.

## Connect a keyboard and terminal

Open **Project → Keyboard and terminal**. Click **Add uppercase circuit** to create a sheet with a keyboard input, a 256-word ROM and a display output. Press Return to send the prefilled text through the circuit. The terminal prints `HELLO, BLOODWIRE!` and stops. Close the panel and inspect the ROM at address `0x61`. Its value of `0x41` converts a lowercase a to a capital A. Try changing it and sending another line.

![The built-in terminal displays the result of typing text through the uppercase circuit](images/terminal.png)

Click each connection to cycle through the matching pins and the disconnected option. The keyboard drives an ordinary 7- or 8-bit Input. The display reads a 7- or 8-bit output, probe or indicator. With **Every tick**, one character travels per simulator tick. Select a Clock to send and sample only on its rising edges. A one-bit output or probe can serve as a write enable. It controls printing, while the keyboard continues to send.

Each submitted ASCII line includes a final line feed. The queue holds 4,096 bytes. Each byte reaches its input before the edge and the display reads the settled value afterward. **Run** can also monitor a circuit without sending a line. **Step** advances one simulator tick. The screen retains eight lines and handles line feed, form feed and backspace. Other nonprinting values appear in hex, except for zero and carriage return which are ignored. Closing pauses the session. Changing the circuit or switching sheets clears the peripheral state.
