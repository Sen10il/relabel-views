# RelabelViews

SolidWorks macro that relabels detail, section and auxiliary views A, B, C... in reading order across all sheets of a drawing. It previews the changes before applying them.

> [!WARNING]
> **Try it on a copy of your drawing first.**
>
> - **It has had limited testing.** It has been run on a real drawing in SolidWorks 2025, but not yet on other versions or PCs.
> - **Typed notes are not updated.** If a note says "SEE DETAIL B" and detail B becomes D, the note will still say B. The macro lists the notes it finds, but you have to fix them by hand.

## Versions

| Version | Status | Get it |
|---|---|---|
| **v2.2.0** | **Use this one.** Relabels auxiliary views too | [Download `RelabelViews.swp`](https://github.com/Sen10il/relabel-views/raw/v2.2.0/RelabelViews.swp) |
| **v2.0.0-beta.1** | Replaced by v2.2.0. Fixed the main v1 bugs | [`RelabelViews.bas`](https://github.com/Sen10il/relabel-views/blob/v2.0.0-beta.1/RelabelViews.bas) |
| **v1.0.0** | Old version, with [known bugs](https://github.com/Sen10il/relabel-views/blob/v1.0.0/README.md#known-bugs) | [Download `RelabelViews.swp`](https://github.com/Sen10il/relabel-views/raw/v1.0.0/RelabelViews.swp) |

See the [changelog](CHANGELOG.md) for what changed.

## What it does

1. Goes through every sheet in order.
2. On each sheet, orders detail, section and auxiliary views top to bottom, and left to right within a row.
3. Shows the planned changes and asks before changing anything.
4. Relabels the views A, B, C ... Z, AA, AB ..., carrying on from one sheet to the next. Letters already on projected view arrows are skipped.
5. Lists typed notes that still use an old letter.

It never saves the drawing. If you don't like the result, close without saving.

## How to use it

1. Download [`RelabelViews.swp`](https://github.com/Sen10il/relabel-views/raw/v2.2.0/RelabelViews.swp).
2. Save your drawing, then open a **copy** of it in SolidWorks.
3. Go to **Tools > Macro > Run** and choose `RelabelViews.swp`.
4. Read the planned changes. Long lists are split into pages. Choose **Yes** to apply them or **No** to cancel.
5. Before saving, check the labels on every sheet, and fix any notes the macro lists.

If the `.swp` won't open, go to **Tools > Macro > New**, delete everything in the code window, and paste in the contents of [`RelabelViews.bas`](RelabelViews.bas). It's the same code as plain text.

### Add a toolbar button

1. Keep the `.swp` somewhere permanent, then go to **Tools > Customize > Commands > Macro**.
2. Drag the last icon, **New Macro Button**, onto a toolbar.
3. Choose the `.swp`, then **OK**.

### Settings

These are at the top of the code. To change them, use **Tools > Macro > Edit**.

| Setting | Default | What it does |
|---|---|---|
| `ROW_TOLERANCE_MM` | `30` | Views whose top edges are within this distance count as one row |
| `SKIP_LETTERS` | `""` | Letters never to use, e.g. `"IOQ"` |

## Limitations

- **Typed references are listed, not fixed.** The macro looks for DETAIL, SECTION or VIEW (or a short form such as DET or SEC) followed by a letter, in notes only. It doesn't check tables, blocks, dimension text or other documents.
- **Auxiliary views need a letter on their arrow.** Those without one are left alone and listed in the preview.
- **Projected view arrows are never relabelled.** Their letters are kept, so the sequence can have gaps.
- **All lettered detail, section and auxiliary views are relabelled.** You can't choose particular sheets or views, or lock a label.
- **Issued drawings get no special treatment.** Relabelling one changes letters that other people or documents may already refer to.
- **I, O and Q are used by default**, although some drafting standards avoid them. Set `SKIP_LETTERS` to change this.
- **Order depends on layout.** It is based on the top and left edges of each view's outline, so an unusual layout may not come out in the order you expect.
- **SolidWorks errors are not explained.** You are told which label failed, but not why.

## Testing

v2.2.0 has been run on a real drawing in SolidWorks 2025, and its logic passed 27 tests on simulated drawings.

These haven't been confirmed on real drawings yet, so take extra care with them:

- Drawings with 40 or more lettered views
- Projected views that have lettered arrows
- Typed notes such as "SEE DETAIL B" being listed correctly
- Multi-sheet drawings where some sheets haven't been opened yet
- Read-only or not-checked-out drawings
- SolidWorks versions other than 2025

If you try one of these, please open an issue to say how it went.

## Ideas for later

- Explain why SolidWorks refused a label
- Skip I, O and Q by default
- Check tables, blocks and dimension text for old letters
## Reporting a problem

Open an issue with the macro version, your SolidWorks version, what you expected and what happened. This repo is public, so don't attach customer or confidential drawings.

If you contribute a `.swp`, note that SolidWorks stores the full path of the folder it was saved in, which can include names. In this copy it has been replaced with a placeholder. Check any new `.swp` before committing it.
