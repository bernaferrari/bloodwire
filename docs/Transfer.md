# Copy circuits between projects

Select components on the canvas. Shift-click to extend a selection, drag a selection box, or press ⌘A for the entire circuit.

| Shortcut | Result |
| --- | --- |
| ⌘C | Copy the selection to the system clipboard. |
| ⌘X | Copy, then remove the selection after the system accepts it. |
| ⌘V | Paste into the active circuit. |
| ⌘D | Duplicate the selection nearby without replacing the clipboard. |
| ⌘Z | Undo one cut, duplicate or paste, including any imported definitions. |

Open a different project or another running copy of Bloodwire and press ⌘V. The group appears near the center of the visible canvas. Bloodwire looks for open space and leaves the new components selected so you can move them together. Further pastes on that sheet look for space below or beside the group.

## What gets copied

The selection retains component order, labels, positions relative to each other, rotations, pin numbers, configured values and memory contents. A wire comes along when both endpoints are selected. Manually routed wires move with the group. Active simulation history stays in the source workspace.

A copied chip carries every definition it uses, including nested chips and custom symbols. Other sheets stay private. A paste can reuse an identical definition with the same name. A conflicting definition gets a unique local name. No link to the original file is needed. Incoming tunnel groups that would connect to an existing destination net get a fresh shared name. Within the same project, copying and duplicating tunnels keeps their names.

## Clipboard behavior

The system clipboard contains UTF-8 text with a versioned Bloodwire marker and a self-contained design. Anyone you share that text with can read the selected components, referenced chips and memory contents. The selection and resulting project each have a 16 MiB limit. A platform may impose a smaller clipboard limit.

If the system clipboard is unavailable or contains unrelated text, Bloodwire can paste the last circuit selection kept in this app session. An unsuccessful system cut leaves the original components in place. A damaged or unsupported Bloodwire selection produces a message and leaves the destination unchanged. Copy and paste in text fields and the HDL editor continue to work with text.
