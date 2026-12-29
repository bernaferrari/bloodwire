# Step back through a simulation

Open **Tiny CPU**, choose **Trace**, then press **S** a few times. Press **Shift+S** to pause and go back one tick. The chip pins, registers, clocks and live RAM all return to their earlier values. The trace ends at that tick.

- **Step back** or **Shift+S** moves back one tick. A clock with a long high or low interval may keep the same level for several ticks.
- **Step** or **S** replays one saved tick. **Run** replays the remaining ticks at the selected speed and continues simulating. Breakpoints still work during replay.
- During live chip inspection, stepping moves the whole design together. Each instance keeps its own memory, even when two chips use the same definition.
- Changing a switch, applying a truth row, driving the terminal, resetting or editing the project clears saved ticks. Change an input after stepping back to explore a new path from the restored state.

Project **Undo** and **Redo** operate separately. A simulation step leaves the drawing and its saved startup values untouched. History lasts for the current session.

## Jump to a recorded sample

1. Open **Tiny CPU** and run it for several ticks. Click a waveform to pin **A**. Click another sample to pin **B**. The trace compares their values and counts transitions.
2. Choose **Go to A** or **Go to B** to restore that sample. **Shift-click** anywhere on a waveform to restore a sample directly. The green marker follows the circuit's current position while both comparison pins stay in place.
3. Choose **Replay** to play the saved ticks at the selected speed. Replay stops at a breakpoint or at the end of the recording. From the end, choose **Replay** again to start from the earlier available pin. The skip-to-end button jumps directly to the latest displayed sample.

**Run** continues computing new ticks after the saved ones finish. **Step back** ordinarily shortens the visible trace. After a jump, the trace keeps the later samples visible while you move between saved ticks. Changing an input from that position removes the abandoned samples. **Save VCD** exports the displayed history, including any later samples retained for comparison.

Trace numbers count events. Several interactive changes can occur in one tick. A sample before an input change, an edit or the retained history window can still be compared even when it has no saved state to restore.

## Pause on a signal

Select a part, choose an output if needed and click **Watch**. Under its waveform choose **Set breakpoint…**. Apply one of these conditions and press **Run** or **Replay**.

| Condition | When simulation pauses |
| --- | --- |
| Value | A known word matches the chosen decimal, binary or hexadecimal value. Resuming skips repeated samples at the same level. |
| Any change | The sampled signal changes, including transitions involving unknown, floating or fault states. |
| Rising edge | A one-bit signal changes from a known 0 to a known 1. |
| Falling edge | A one-bit signal changes from a known 1 to a known 0. |

Only one breakpoint is active at a time. Use the × beside it to disarm it. Jumping directly to a sample skips intermediate triggers. Replay checks every tick. For changes between settled samples, see [Gate timing](Timing.md).

## How far back can I go?

Bitloom keeps up to **128 ticks** and **131,072 individual changes** across the available past and future. It drops the oldest complete ticks as needed. A single tick that exceeds the change limit still runs to completion. Its result becomes the new starting point, so stepping back can never expose a partially updated circuit.

The simulator records changed output pins, random-generator seeds and individual RAM writes. It distinguishes an unwritten cell from a live override so reversing the first write reveals the startup image. Going back exchanges recorded and live values in reverse order. Going forward performs the same exchanges in the original order. The [simulation engine](Engine.md) updates affected input pins, resolves shared buses and restores clock-edge detection without re-evaluating feedback loops.

## Verification

Run these commands from the repository root.

```sh
blood test -k rewind
blood test -k "trace history"
blood bench -k 1024 --samples 16 --warmup-ms 200 --min-ms 200
```

The tests compare every internal pin, register, clock detector, random-generator seed and written RAM cell with an independent run from reset. They also exercise the toolbar, live inspection, watch list, breakpoints and both history limits.

The recording benchmark connects 1,024 alternating registers in a ring so every register changes on each rising edge. One `sim_record1024` iteration records a rising and a falling edge. One `sim_rewind1024` iteration reverses and replays a rising edge. Both exclude drawing, file access and graph compilation.
