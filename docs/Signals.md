# Explain a signal

Select one component or wire on the board and choose **Explain signal** in the inspector. Bloodwire pauses the simulation and shows the current tick. The top card gives the selected value. Follow the driver rows below it to see where that value came from.

## Try it with the half adder

1. Open **Examples → Half adder**. Select **Sum** and choose **Explain signal**.
2. The output is high. The card shows `1 ⊕ 0 = 1`. Click the **XOR** row to see both input pins and their sources.
3. Click **B** to find the low input. Choose **Show on board** or press **Return** to center it on the canvas.
4. Toggle B and inspect **Sum** again. Both inputs are high. Their count is even, so XOR returns zero. Inspect **Carry** to see why AND now gives one.

**Back** or **Backspace** retraces one step and restores the input page you were viewing. **Start over** returns to the first signal. **Escape** closes the debugger without changing the selection. Start the simulation again with **Run** when you are ready.

## Read the driver list

- A selected wire opens at the receiving pin. **Pin value** shows the signal that reaches that pin after the simulator combines any drivers. **Driver value** shows what each source contributes.
- A component opens at its output or observed value. Switch pins with the arrows beside the name to compare outputs such as an adder’s sum and carry. Larger input lists have page arrows.
- Buses show binary digits with bit zero on the right. Fully known words also show hexadecimal and unsigned decimal values. Unknown bits retain their individual positions.
- A named tunnel can lead to another tunnel on the same sheet. A chip output leads inside the exact instance that supplies it. Follow an internal input to return to the corresponding parent connection. **Show on board** inside a chip opens that instance in the live inspector.
- **Feedback to step** identifies a signal already in the current path. Follow a different input or go back to the referenced step. This prevents an endless walk through a latch or feedback loop.

## Investigate a surprising result

| Reading | What to check |
| --- | --- |
| `Z` | The signal floats. Look for an unconnected pin, a disabled driver or an undriven tunnel. An open carry or borrow input defaults to zero. |
| `X` | One or more bits are unresolved. Check selector pins and floating inputs. A known low can still force an AND result to zero even with an unknown input. |
| `!` | Check for conflicting drivers or pins of different widths. Follow a faulting source to find an earlier fault such as division by zero. |
| Feedback did not settle | The simulator could not reach a stable state. Values may be intermediate. Follow the loop to check its feedback path. |

For a register or flip-flop, the output reflects stored state. The inputs shown are their **current** values and may have changed since the last active edge. Use **Trace** to compare recorded events.
