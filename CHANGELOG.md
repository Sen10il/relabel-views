# Changelog

## v2.2.0 - 2026-12-22

First v2 release with a ready-to-run `.swp`. Compiled and run on a real drawing in SolidWorks 2025. The logic also passed 27 tests on simulated drawings.

### Added

- Auxiliary views are now relabelled in the same sequence as detail and section views, if their arrow has a letter

### Changed

- Only letters on projected view arrows are kept and skipped. v2.0.0-beta.1 did this for auxiliary views too

## v2.0.0-beta.1 - 2026-12-22

A colleague reviewed v1 and rewrote it. This version is based on that rewrite, with a few additions.

Released for testing, before it had been run on a real drawing. The logic passed 22 tests on simulated drawings.

### Added

- Letters on auxiliary and projected view arrows are kept, and are never given to a detail or section view
- Lists any typed notes that still use an old letter, so you can fix them by hand
- Warns that typed notes are not updated before you choose **Yes**
- Warns if the drawing is read-only
- Stops if a sheet isn't loaded, instead of possibly missing its views

### Fixed

- Long previews and failure lists were cut off. They are now split into pages
- Views could be left labelled `TMP1`, `TMP2`... If any label can't be set, all the old labels are now put back. If that fails too, you are told not to save
- Problems setting temporary labels went unnoticed
- The macro carried on when a label couldn't be read. It now stops before changing anything

### Changed

- **No** is now the default answer when asked to go ahead
- The code no longer uses the SolidWorks type libraries, so it shouldn't be tied to one SolidWorks version

## v1.0.0 - 2026-12-22

First public version. Relabels detail and section views in reading order across all sheets, with a preview first.

It has [known bugs](https://github.com/Sen10il/relabel-views/blob/v1.0.0/README.md#known-bugs).
