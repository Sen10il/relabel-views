# RelabelViews

SolidWorks macro that relabels detail and section views A, B, C... in reading order across all sheets of a drawing. It previews the changes before applying them.

> [!WARNING]
> **This is an early version with known bugs. Try it on a copy of your drawing first.**
>
> - **Typed notes are not updated.** If a note says "SEE DETAIL B" and detail B becomes D, the note will still say B and will point to the wrong view. Check every typed reference by hand.
> - **On large drawings the preview is cut off**, so you may be approving changes you can't see.
> - **If something fails part-way, views can be left labelled `TMP1`, `TMP2`...** Look for these before saving.

## What it does

1. Goes through every sheet in order.
2. On each sheet, orders detail and section views top to bottom, and left to right within a row.
3. Shows the planned changes and asks before changing anything.
4. Relabels the views A, B, C ... Z, AA, AB ..., carrying on from one sheet to the next.

It never saves the drawing. If you don't like the result, close without saving.

## How to use it

1. Download `RelabelViews.swp`.
2. Save your drawing, then open a **copy** of it in SolidWorks.
3. Go to **Tools > Macro > Run** and choose `RelabelViews.swp`.
4. Read the planned changes, then choose **Yes** to apply them or **No** to cancel.
5. Before saving, check:
   - every sheet has the labels you expect
   - no label starts with `TMP`
   - typed notes that mention a view still point to the right one

If the `.swp` won't open, go to **Tools > Macro > New**, delete everything in the code window, and paste in the contents of `RelabelViews.bas`.

### Settings

These are at the top of the code. To change them, use **Tools > Macro > Edit**.

| Setting | Default | What it does |
|---|---|---|
| `ROW_TOLERANCE_MM` | `30` | Views whose top edges are within this distance count as one row |
| `SKIP_LETTERS` | `""` | Letters never to use, e.g. `"IOQ"` |

## Files

| File | Purpose |
|---|---|
| `RelabelViews.swp` | The macro to run in SolidWorks |
| `RelabelViews.bas` | The same code as plain text, for reading and reviewing |

SolidWorks stores the full path of the folder a `.swp` was saved in, which can include names. In this copy it has been replaced with a placeholder. If you update the `.swp`, check it for personal details before committing it.

## Known bugs

These come from reading the code. They have not all been reproduced in SolidWorks.

| # | Bug | Effect | Workaround |
|---|---|---|---|
| 1 | The preview uses a message box, which holds about 1,024 characters (roughly 35 views) | The rest of the list and the "Go ahead?" question are cut off. The list of failures has the same limit | Check every sheet by hand on large drawings |
| 2 | The macro doesn't check that the temporary labels in the first pass were applied | A problem at this stage goes unnoticed and the macro carries on | Check all labels before saving |
| 3 | If a final label can't be applied, the view isn't put back to its old label | The view can be left as `TMP1`, `TMP2`... The message gives the label it should have, not the one it was left with | Fix the label by hand, or close without saving |
| 4 | If a label can't be read, it shows as `?` and the macro carries on | The view still uses up a letter, and relabelling it will probably fail | Choose **No** if you see a `?` in the preview |
| 5 | Errors from SolidWorks are hidden | You are told a label failed, but not why | None |

## Limitations

- **Typed references are not updated or listed.** See the warning at the top.
- **Auxiliary views are ignored.** Their arrows can have letters too, so you could end up with both a "View A" and a "Section A".
- **All detail and section views are relabelled.** You can't choose particular sheets or views, or lock a label.
- **Issued drawings get no special treatment.** Relabelling one changes letters that other people or documents may already refer to.
- **There is no read-only warning.** On a read-only or not-checked-out file, you could relabel everything and then be unable to save.
- **I, O and Q are used by default**, although some drafting standards avoid them. Set `SKIP_LETTERS` to change this.
- **Order depends on layout.** It is based on the top and left edges of each view's outline, so an unusual layout may not come out in the order you expect.
- **Other SolidWorks versions are untested.** The macro was made in SolidWorks 2025 and relies on SolidWorks type libraries, so it may not run on older versions.

## Work to do

### Before general use

- [ ] Warn in the confirmation box that typed notes won't update
- [ ] Shorten the on-screen preview and write the full list to a text file
- [ ] Check every temporary label, and restore the originals if one fails
- [ ] Stop before changing anything if a label can't be read
- [ ] Show the label a view was left with when relabelling fails
- [ ] Include auxiliary views, or warn when a drawing has them
- [ ] Get the code reviewed

### Improvements

- [ ] Scan notes and list any that mention a changed label
- [ ] Warn if the drawing is read-only
- [ ] Report the actual SolidWorks error when a label fails
- [ ] Decide whether to skip I, O and Q by default

### Testing

Use copies of real drawings, on more than one PC.

- [ ] Multi-sheet drawing, freshly opened, without clicking through the sheets first. The macro doesn't activate each sheet, so check positions and labels on all of them
- [ ] Drawing with 40 or more detail and section views
- [ ] Drawing with auxiliary views
- [ ] Drawing with typed "SEE DETAIL X" notes
- [ ] Read-only or not-checked-out drawing
- [ ] Oldest SolidWorks version in use

## Reporting a problem

Open an issue with your SolidWorks version, what you expected and what happened. This repo is public, so don't attach customer or confidential drawings.
