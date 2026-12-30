# Test bench

Choose **Project → Test bench** or press **⌘B**. Bloodwire pauses the board and opens an editable grid for the active circuit.

When a truth table is available, the first grid is a snapshot of it. Otherwise, **Startup · tick 0** gives you one reproducible case from a fresh simulation of the circuit. The board stays paused at its current tick. These generated expectations record existing behavior. Enter values from your specification to check whether the circuit does what you intend.

## Try a failure

1. Open **Half adder** in Examples, then open **Test bench**.
2. In the first row, both inputs are zero. Click the cycle control beside **Sum** to change its expected value from 0 to 1.
3. Choose **Run all** or press **Return**. The first case fails. The grid shows the observed value beneath the expectation, and the message identifies the pin and both values.
4. Choose **Replay case 1**. Bloodwire applies the case to the circuit, selects the failing output and pauses. Choose **Explain signal** to inspect the driver.
5. Reopen the bench, correct **Sum** and run the cases again. The draft keeps your expectations between edits to the circuit.

## Edit and run

- Type unsigned decimal, hexadecimal such as `0xF`, or binary such as `0b1111`. Use underscores to group digits. The value must fit the pin width.
- The cycle control on a single bit steps through `0`, `1` and `-`. A dash holds an input at its previous value or skips an expected output. On the first row, a held input starts with the current project value, including changes made since the last run. Use an explicit first value for a repeatable test. `?` and `*` work the same way.
- Expect `X` for an unknown word, `Z` for high impedance or `E` for a fault. The grid displays observed numbers in decimal.
- Click a case number or result to select a row. **Add row** appends a copy of its inputs with unchecked outputs. **Duplicate** inserts an exact copy after the selection.
- **Capture board** appends the current pin values only. To reproduce a register, counter or RAM value, add the input changes and clock edges that produced it before the captured row.
- **New** starts a blank set. The reset arrow creates a fresh snapshot. **Open** loads a file. A second click confirms replacement of edited cases.
- A **Setup** row drives inputs without checking outputs. A run needs at least one expectation. A case with several wrong outputs counts as one failed case. **Next failure** visits each individual mismatch across pages.
- **Run all** uses a fresh, private simulation. **Replay** starts from the same initial state, runs every case through the selection and replaces the live simulation and trace with that final sample. The circuit layout, initial memory image and clock configuration stay intact.

## Clocked example

Open **Memory bench** and load the following CSV. The first case presents address 0, data 15 and a write enable. The second supplies a rising edge. The last two cases read a different address and return to the stored word.

```csv
Address,Data,Write,Pulse,Read
0,0xF,1,0,10
-,-,-,1,15
1,0,0,0,11
0,0,0,1,15
```

Each row applies its input changes together and waits for the circuit to settle. Clock columns drive explicit low and high levels. Change the level between rows to trigger an edge. A row does not advance a free-running clock. Replaying a row leaves the driven clock level visible until the next board update resumes normal clock operation.

## Keep and share cases

Use **Save CSV** to keep a set after quitting. Cases belong to the current editing session and are saved separately from the circuit. Import accepts CSV, whitespace-separated columns and compact one-bit rows such as `01 -> 10`. Name each column after a distinct input, button, clock, output, probe or display. You can test a subset of signals and put them in any order. Include at least one output or display. Omitted inputs retain their circuit values.

The same files work with **Run test vectors** and the command-line vector runner. Each file supports up to 256 columns, 4,096 cases and 1 MiB.

Bloodwire matches drafts by project and circuit name when tabs move. Save before renaming a circuit. Up to eight inactive drafts stay in memory, with a combined estimated limit of 32 MiB. Save large or important sets before switching circuits.
