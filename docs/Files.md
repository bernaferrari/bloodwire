# Projects, recent files and recovery

Use **Project → Open project or import** (⌘O) to open a saved design. **Save** (⌘S) writes the current native project atomically. **Save as** (⇧⌘S) chooses a new destination for that project, including its undo and redo history. Opening an interchange format creates an unsaved copy. The first Save asks where to put the new `.bloodwire` file.

**Project → Recent files** lists the last ten designs you opened, imported or saved. The folder appears below each filename. Select a row to reopen it, use × to remove one entry, or use **Clear list** to forget them all. Removing an entry leaves the original file intact. Exports, test vectors, recovery snapshots and failed opens stay out of the list. Missing files stay listed until you remove them or newer files take their place.

## Before closing or switching projects

When you leave an edited project, choose **Save**, **Don’t save** or **Cancel**. Canceling the file picker or encountering a write error keeps the project open. A failed import leaves the active project and its history intact. Undo can also bring back the previous project after a successful switch.

An unsaved HDL editor draft gets a separate prompt when you close the window. Save the circuit as a project and the draft as source. Canceling the source file picker takes you back to the editor.

## Recover a workspace

1. Open **Project → Recover last workspace**. If the latest snapshot is missing or damaged, Bloodwire tries the preceding valid copy and tells you when it uses that fallback.
2. To go back one snapshot yourself, choose **Project → Recent files → Recover previous snapshot**.
3. Check the recovered circuit and choose **Save** to give it a destination. Recovery opens an independent copy.

The desktop app checks for pending backups about once a second outside drag gestures. It retries after a failed write. Recovery keeps two snapshots for the app, shared across projects. It does not retain a complete edit history or unsaved HDL source. Save projects and source files explicitly to keep them.

Bloodwire stores `Recovery.bloodwire`, `Recovery.previous.bloodwire` and `Recent.json` under `~/Library/Application Support/Bloodwire/` on macOS and `~/.local/state/bloodwire/` elsewhere. The recent list stores absolute file paths. Headless rendering and command-line exports leave the desktop list alone.

**Project → Color theme** saves the theme name in `Theme.txt` in that same folder. The setting follows you across projects. A missing or invalid preference falls back to Blood. Changing the theme leaves the project and undo history untouched.
