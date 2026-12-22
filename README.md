# RelabelViews

SolidWorks macro that relabels detail and section views A, B, C... in reading order across all sheets of a drawing. It previews the changes before applying them.

> [!WARNING]
> **Try it on a copy of your drawing first.**
>
> - **v2 is a beta.** Its logic has been tested on simulated drawings, but it has not been run in SolidWorks yet.
> - **Typed notes are not updated.** If a note says "SEE DETAIL B" and detail B becomes D, the note will still say B. v2 lists the notes it finds, but you have to fix them by hand.

## Versions

| Version | Status | Get it |
|---|---|---|
| **v2.0.0-beta.1** | Needs testing. Fixes the main v1 bugs | [`RelabelViews.bas`](RelabelViews.bas), see [Install v2](#install-v2) |
| **v1.0.0** | Ready-to-run `.swp`, with [known bugs](https://github.com/Sen10il/relabel-views/blob/v1.0.0/README.md#known-bugs) | [Download `RelabelViews.swp`](https://github.com/Sen10il/relabel-views/raw/v1.0.0/RelabelViews.swp) |

See the [changelog](CHANGELOG.md) for what changed.

## What it does

1. Goes through every sheet in order.
2. On each sheet, orders detail and section views top to bottom, and left to right within a row.
3. Shows the planned changes and asks before changing anything.
4. Relabels the views A, B, C ... Z, AA, AB ..., carrying on from one sheet to the next. Letters already on auxiliary or projected view arrows are skipped.
5. Lists typed notes that still use an old letter.

It never saves the drawing. If you don't like the result, close without saving.

## Install v2

1. In SolidWorks, go to **Tools > Macro > New** and save the macro as `RelabelViews_v2.swp`. The macro editor opens.
2. Delete everything in the code window.
3. Open [`RelabelViews.bas`](RelabelViews.bas), copy all of it, and paste it into the code window.
4. Choose **Debug > Compile** to check for errors, then save.

## Run it

1. Save your drawing, then open a **copy** of it in SolidWorks.
2. Go to **Tools > Macro > Run** and choose the macro.
3. Read the planned changes. Long lists are split into pages. Choose **Yes** to apply them or **No** to cancel.
4. Before saving, check the labels on every sheet, and fix any notes the macro lists.

### Settings

These are at the top of the code. To change them, use **Tools > Macro > Edit**.

| Setting | Default | What it does |
|---|---|---|
| `ROW_TOLERANCE_MM` | `30` | Views whose top edges are within this distance count as one row |
| `SKIP_LETTERS` | `""` | Letters never to use, e.g. `"IOQ"` |

## Limitations in v2

- **Typed references are listed, not fixed.** The macro looks for DETAIL, SECTION or VIEW (or a short form such as DET or SEC) followed by a letter, in notes only. It doesn't check tables, blocks, dimension text or other documents.
- **Auxiliary and projected view arrows are never relabelled.** Their letters are kept, so the sequence can have gaps.
- **All detail and section views are relabelled.** You can't choose particular sheets or views, or lock a label.
- **Issued drawings get no special treatment.** Relabelling one changes letters that other people or documents may already refer to.
- **I, O and Q are used by default**, although some drafting standards avoid them. Set `SKIP_LETTERS` to change this.
- **Order depends on layout.** It is based on the top and left edges of each view's outline, so an unusual layout may not come out in the order you expect.
- **SolidWorks errors are not explained.** You are told which label failed, but not why.

## Work to do

### Before v2.0.0

- [ ] Compile and run it in SolidWorks
- [ ] Add a ready-to-run `.swp`, with personal details removed

Test on copies of real drawings, on more than one PC:

- [ ] Multi-sheet drawing, freshly opened, without clicking through the sheets first
- [ ] Drawing with 40 or more detail and section views
- [ ] Drawing with auxiliary views, and with projected views that have arrows
- [ ] Drawing with typed "SEE DETAIL X" notes. Check that they are listed and that SolidWorks' own view labels are not
- [ ] Read-only or not-checked-out drawing
- [ ] Oldest SolidWorks version in use

### Later

- [ ] Report the actual SolidWorks error when a label fails
- [ ] Decide whether to skip I, O and Q by default
- [ ] Check tables, blocks and dimension text for old letters

## Reporting a problem

Open an issue with the macro version, your SolidWorks version, what you expected and what happened. This repo is public, so don't attach customer or confidential drawings.

If you contribute a `.swp`, note that SolidWorks stores the full path of the folder it was saved in, which can include names. Check it before committing.
