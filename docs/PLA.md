# Import a PLA cover

A programmable logic array (PLA) file describes which combinations of inputs turn each output on. In Bloodwire, choose **Project → Open project or import** and select a `.pla` file. Each product becomes editable wiring and gates. Use **Save as** to keep the new project. The PLA file stays unchanged.

To add a PLA to an existing project, choose **Project → Import chip**. Click the canvas to place an instance, then double-click the chip to inspect its definition.

## Try a half adder with three outputs

Save this example as `adder.pla`.

```text
# Half adder with a third output that reports either input
.i 2
.o 3
.ilb A B
.ob Sum Carry Any
.type f
.p 3
01 101
10 101
11 011
.e
```

The left column is the input pattern in label order. Each `1` on the right connects that product to the corresponding output. In `01 101`, A must be low and B high. The product feeds **Sum** and **Any**. In `11 011`, both inputs are high and the product feeds **Carry** and **Any**.

| A | B | Sum | Carry | Any |
| --- | --- | --- | --- | --- |
| 0 | 0 | 0 | 0 | 0 |
| 0 | 1 | 1 | 0 | 1 |
| 1 | 0 | 1 | 0 | 1 |
| 1 | 1 | 0 | 1 | 1 |

Try **Play all rows** to follow the three shared AND gates. Each gate drives two destinations. The importer also shares inverters and repeated subexpressions. Products and output sums wider than eight pins use balanced trees of gates.

## Wildcards and output phase

On the input side, `-` accepts either value. On the output side, `0` and `-` make no connection for that product. Other matching products can still assert the same output. The importer uses the union of all matching rows. Row order does not set priority.

```text
.i 3
.o 2
.ilb A B Enable
.ob Active Inactive
.phase 10
1-1 11
-11 11
.e
```

Both products feed both outputs. The phase mask keeps **Active** high when Enable and either input are high. Its second bit inverts the same signal for **Inactive**. Replacing a row with `--- 11` connects both outputs to a constant high before phase inversion.

## File rules

| Directive | Meaning |
| --- | --- |
| `.i N`, `.o M` | Required input and output counts, each from 1 to 64. |
| `.ilb`, `.ob` | Optional pin labels separated by spaces or tabs. Put each list after its count. Use unique labels of at most 128 bytes. Unnamed pins use `I0`, `I1`, `Y0`, `Y1` and so on. |
| `.type f` | Optional. Lists the products that assert each output. Other cover types are unsupported. |
| `.phase BITS` | Optional. Supply one bit per output after `.o`. A zero inverts that output. |
| `.p N` | Optional product count. Counts repeated rows and rows with no connections. An empty cover requires `.p 0`. |
| `.e` or `.end` | Optional end marker. Only comments and blank lines may follow it. |

Put headers before the products. Each row contains two patterns separated by whitespace. Use exactly one symbol per input and per output. A `#` starts a comment anywhere on a line. Duplicate patterns share a single product. Incorrect widths, ambiguous labels and unsupported directives stop import before a new project opens.

Bloodwire reads UTF-8 files up to 1 MiB, lines up to 16 KiB, and up to 4,096 products. Generated circuits must fit the native project limits, including 100,000 wires per sheet. The compiler works directly from the product list. Covers with more than twelve inputs can still be simulated and checked with test vectors even when the exhaustive truth table is unavailable.

## Command line

Use a path or send a PLA file through standard input.

```sh
out/Bloodwire --check adder.pla
out/Bloodwire --truth adder.pla
out/Bloodwire --convert adder.pla > adder.bloodwire
out/Bloodwire --verilog adder.pla > adder.v
out/Bloodwire --svg - < adder.pla > adder.svg
```
