# Gate timing

Open **Gate timing** from the project menu to compare two truth-table rows. The first row defaults to the live input values. The second flips one input bit, preferring the change that affects the most outputs. Use the arrows to select different rows, or swap the two to examine the opposite transition. Rows are numbered from zero with the first input in the most significant position.

The plot shows one stable interval before time zero. At time zero all changed inputs switch together. Horizontal distances use simulated time units, abbreviated **u**. The first lanes show outputs and probes, followed by inputs and internal signals. The page controls reveal additional gates, including gates inside reusable chips. Multibit lanes show hexadecimal words where space allows.

- Use **−** and **+** beside a gate to set its delay between 1 and 16 units. All outputs of that gate share the delay. Separate instances of a chip have independent delays.
- A dash indicates a connection, source or display with no gate delay.
- **Last change** gives the final transition time. If a signal briefly leaves a known value and returns to it, the intervening interval turns orange. Its label gives the shortest pulse width on that lane. The total counts pulses on every displayed signal across all pages, including copies at output pins.
- **Reset delays** restores the defaults. Closing the window discards overrides. The analysis uses a copy of your circuit and leaves its inputs, history and project file intact.

## Try a one-unit glitch

Wire one input A directly to an AND gate and also through a NOT gate to the other AND input. Connect the result to an output. Both truth rows give zero. Compare row 0 to row 1. The direct path goes high immediately and the inverted path stays high for one unit. The AND output rises at time 2 and falls at time 3. Increase the inverter delay to widen the pulse. Swap the rows and the pulse disappears.

## Delay model

These are illustrative **transport delays**. A gate schedules every change it computes, including pulses shorter than its own delay. Arrivals at a single time are applied together. Zero-delay wiring, including chip boundaries, settles before gates calculate new outputs. The live simulator and the truth table continue to use ideal logic.

| Default delay | Parts |
| ---: | --- |
| 0 | Inputs, constants, displays, wires, tunnels, chip boundaries, split, join, reverse, slice and extension |
| 1 | NOT, buffer, tri-state, MOS switches, controlled inverter and pulls |
| 2 | Basic gates, decoder, bit selector, shifts and rotate |
| 3 | XOR, XNOR, parity, mux, demux, encoders and barrel shifter |
| 4 | Add, subtract, negate, compare, bit count and ROM |
| 6 | Multiply and divide |

Use an acyclic combinational circuit that supports a truth table, with at most twelve input bits. Analysis also limits expanded circuit size, pin count and event work. If a design exceeds those bounds, analyze a smaller subcircuit. Pulse detection compares consecutive whole signal values. A bus bit returning on its own while the rest of the word changes requires a splitter or bit selector to observe independently.

The units do not represent the timing of physical hardware. The model omits electrical loading, metastability, clock setup and hold, and inertial filtering.
