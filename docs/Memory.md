# RAM and ROM

Select a RAM or ROM and open **Memory** in the inspector. This pauses playback. The left column shows the startup image stored in your project. The right column shows the current simulation. A blue arrow marks the address input, and **At input** jumps there. Select a row to make it the starting point for an edit.

The grid and its side panel use hexadecimal numbers. For decimal or binary input, use **Go to…** or **Edit word**. These two dialogs accept decimal, `0x` hexadecimal and `0b` binary.

## Editing the startup image

| Action | Behavior |
| --- | --- |
| **Write** | Write consecutive words starting at **From**. The **Through** field is ignored. |
| **Fill range** | Repeat the pattern from **From** through **Through**, including both endpoints. |
| **Zero** | Clear the selected range. |
| **All addresses** | Select the entire range without changing data. |
| **Live → startup** | Copy every known RAM change to the startup image in one edit. Any unknown live word blocks the operation. |

For an alternating 8-bit pattern from address 16 through 31, enter `10` and `1F` in the range fields, type `AA 55` in the words field, and choose **Fill range**. Write and fill accept spaces or commas between words. A value too wide for the memory or a write beyond its end cancels the entire edit.

Changing startup data resets the simulation, including live RAM. Save live data first if you need to keep it. The undo and redo arrows at the bottom work on edits made during this visit. After closing the viewer, project undo and redo still include those edits.

## Finding data

Choose **Startup** or **Live** next to **Find**, enter a hex word, and use the arrows to search in either direction with wraparound. Use the arrows beside the live change count to visit RAM addresses where the live word differs from startup. An unknown value counts as a difference. Equal writes are skipped.

## Hex files

**Load hex** replaces the startup image. Missing words start at zero. **Save startup** writes the project image. **Save live hex** writes current RAM, provided every word is known.

Files contain hexadecimal words separated by spaces, commas or newlines. The optional `0x` prefix is accepted. An `@` followed by a hexadecimal address moves the cursor, and a decimal count followed by `*` repeats a word. Both `#` and `//` start comments.

```text
@00 1A 2B 3C
@10 4*FF 00 80  # four FF words followed by 00 and 80
```

Files are limited to 16 MiB and 1,048,576 expanded word writes. Each write must fit the selected memory.
