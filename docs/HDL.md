# From Verilog to editable gates

Choose **Project → HDL editor**. Choose **Verilog sample** if a different program is open. The starter module combines two four-bit values and reports the parity of its result.

1. Choose **Check**. The status line reports how many circuits and components the source describes. If a statement fails, the editor returns to its line.
2. Choose **Build circuit** or press ⌘Return. Each module becomes an editable sheet. Named instances become reusable chips that point to the imported definitions.
3. Set `a` to 5 and `b` to 3. With `select` low, `glow` is 6 and `parity` is 0. Toggle `select` to get 8 and 1.
4. Undo once to remove the generated sheets together. The original project and its active sheet return.

**Open** inside the editor loads UTF-8 source from a `.v`, `.sv`, `.vhd`, `.vhdl` or `.txt` file. The editor detects the language from the source. Select **VHDL sample** to try [VHDL input](VHDL.md). **Save as** writes the source separately from the circuit project. The draft stays available across closing and reopening the editor during this session. Save it before quitting. The editor normalizes line endings to LF and displays tabs as two spaces.

**New** clears the editor. **Verilog sample** reloads the starter module. Click a numbered row to type, use Return to split a line and Backspace at its start to join it to the previous line. Use ↑ and ↓ to move between lines and the page controls for longer modules. Paste can insert several lines. Selection, copy and keyboard editing history are local to a line. **Copy all** puts the entire document on the clipboard.

Opening a Verilog file from the main project menu imports the schematic as a separate document. To add modules to a project already open, use **Open** inside the editor instead.

## Try a hierarchy

Paste these two modules into a blank editor. The `vote` circuit uses two instances of `pair`. Turn on A and B, then turn B off and C on. The output stays high in both cases.

```verilog
module pair(input a, b, output both, either);
  assign both = a & b;
  assign either = a | b;
endmodule

module vote(input a, b, c, output y);
  wire ab, any_ab, tie, any_vote;
  pair first(.a(a), .b(b), .both(ab), .either(any_ab));
  pair second(.a(any_ab), .b(c), .both(tie), .either(any_vote));
  assign y = ab | tie;
endmodule
```

The first module that no other module instantiates opens as the top sheet. Input and output order follows each module's port list. A duplicate sheet name gets a numeric suffix. References within the imported hierarchy remain linked.

## Supported source

This editor synthesizes an unsigned, combinational subset of Verilog. It accepts the following constructs.

- Module headers with inline directions or a separate list of port declarations. Declare all nets before use. Assignments can refer to another net driven by a later statement.
- Single-bit ports and unsigned descending buses from `[1:0]` to `[63:0]`. Use `wire` or `logic` declarations, optional initial expressions on wires and continuous `assign` statements.
- Decimal integers and sized binary, octal, decimal and hexadecimal constants such as `4'b1010` and `16'hFC_04`. Underscores are allowed in numeric literals.
- Parentheses, unary `+`, `-`, `~`, `!`, bitwise and reduction operators, comparisons, logical `&&` and `||`, arithmetic `+`, `-`, `*`, `/`, `%`, logical shifts and `condition ? when_true : when_false`.
- Constant bit selections, contiguous slices and concatenation, including `assign {carry, sum} = a + b + cin;`. The combined bus must fit within 64 bits. Mismatched widths are zero-extended or truncated to their low bits.
- Module instances with explicit named connections to every pin. Inputs can be expressions. Each output connects to one declared net. The compiler rejects overlapping drivers, unconnected outputs, combinational loops and recursive module definitions.
- Line and block comments and the default net type directives for `none` and `wire`.

Procedural blocks, event controls, clocks as timing sources, memories, parameters, generate loops, signed values, unknown and high-impedance literals, macro expansion and testbench constructs are outside this subset. A circuit exported as Verilog may therefore use features the importer cannot read. Keep the native project to preserve positions, annotations, sequential state and the full component library.

Source files can contain up to 256 KiB and 32,768 tokens. The editor displays up to 4,096 lines. A compilation accepts at most 64 modules with 128 ports each. A single generated module may contain up to 8,192 components and 32,768 wires. Standard project and simulation limits also apply.
