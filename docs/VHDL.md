# Build a circuit from VHDL

Open **Project → HDL editor** and choose **VHDL sample**. Click **Check** to validate the three-input voter, then **Build circuit** or ⌘Return. Click any two inputs and the output goes high. The voter becomes an editable sheet. One undo removes the sheet. Save the original HDL text separately with **Save as** in the editor.

**Project → Open project or import** accepts UTF-8 `.vhd` and `.vhdl` files. It opens the schematic as a separate document. To add a definition to the current project and place an instance, use **Project → Import chip**.

![Voting circuit source in the HDL editor](images/vhdl.png)

## Try a four-bit selector

Paste this into a blank HDL editor. The importer detects the language from the first library, use or entity declaration, skipping blank lines and comments.

```vhdl
library ieee;
use ieee.std_logic_1164.all;

entity Selector is
  port (
    D : in std_logic_vector(3 downto 0);
    Swap : in std_logic;
    Q : out std_logic_vector(3 downto 0)
  );
end entity Selector;

architecture rtl of Selector is
  signal flipped : std_logic_vector(3 downto 0);
begin
  flipped <= D(1 downto 0) & D(3 downto 2);
  Q <= flipped when Swap = '1' else D;
end architecture rtl;
```

Set D to `1001`, decimal 9. When Swap goes high, the two-bit halves exchange places and Q becomes `0110`, decimal 6. The schematic uses a splitter, a joiner and a multiplexer. Try **Play all rows** to check all 32 input combinations.

## Supported syntax

- One entity and its architecture per file. Names are case-insensitive. Pin labels preserve their spelling in the declaration.
- Input and output ports of type `std_logic` and `std_logic_vector`. A comma-separated group can share a type. The architecture may declare internal signals. Each driven signal has one source.
- One to 64 bits per vector. Use constant indices from 0 through 65,535. Both `7 downto 4` and `4 to 7` are four-bit vectors. The leftmost position is the most significant bit. Slices must follow the declared direction.
- Concurrent whole-signal assignments using `<=`. Forward references to declared signals work. Every branch of a conditional assignment must match the destination type and width.
- Boolean and bitwise `not`, `and`, `or`, `xor`, `nand`, `nor` and `xnor`. Use parentheses when mixing logical operators. Use `=` and `/=` for equality and inequality tests in conditions.
- Constant indices, slices and concatenation with `&`. Scalar bits use single quotes, as in `'1'`. Vector literals include `"1010"`, `X"A"` and `O"7"`. Vector assignments also accept `(others => '0')` and `(others => '1')`.
- Chained conditional assignments using `value when condition else fallback`. Comparisons produce Boolean conditions. A scalar logic condition uses its high state to choose the first branch.

This is a combinational import subset. The importer recognizes library and use clauses without loading external packages. Processes, clocks and delays, arithmetic packages, multiple entities, component instances, generics, selected assignments using `with … select`, assignments to individual slices and unknown or high-impedance literals are unsupported. A generated simulation model may contain constructs outside this subset. Use the native project to preserve the exact circuit and its layout.

If checking fails, read the line number in the editor and inspect the indicated statement. For example, `'1'` is a scalar and `"1"` is a one-bit vector. The importer rejects mismatches before adding a sheet. Source limits are 256 KiB, 32,768 tokens and 128 ports.

## Command line

Save the selector as `selector.vhd` and run the following commands from the project directory.

```sh
out/Bloodwire --check selector.vhd
out/Bloodwire --truth selector.vhd
out/Bloodwire --convert selector.vhd > selector.bloodwire
out/Bloodwire --svg - < selector.vhd > selector.svg
```
