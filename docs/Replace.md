# Replace a component

Select one part and press **X** or choose **Replace component** in the inspector. Type a name to filter matching parts and chips. Click a result or use ↑ and ↓ followed by Return. Escape closes the chooser without editing.

Bloodwire checks every input and output in order, including unused pins. The direction, count and width of each pin must match. The row shows the new pin names. For example, replacing an adder with a subtractor keeps the wire on carry-in connected to borrow-in. Multi-input gates keep their input count and data width.

Replacement preserves the label, position, rotation, wire routes and part index. Compatible arithmetic parts keep signed mode. Compatible storage parts keep the configured initial word and clock edge. The simulation resets. Undo restores the previous component in one step.

The chooser excludes recursive chips, memory devices, circuit interface terminals, named tunnels and components whose settings would be lost. Replacing a chip instance leaves its definition and other instances alone.
