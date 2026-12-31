This is a Blood package (`package.blood` + `.blood` files).
Run `blood guide` for syntax/laws, `blood guide std` for typed stdlib signatures, and `blood guide list` for all topics.
Run `blood check` and `blood test` after edits (both auto-sync disk).

## Layout

Everything under `src/` is one namespace, `photoslop`. Folders only group files, so definitions can move without touching callers.

- `src/main.blood`: command line and program entry
- `src/app/`: editor loop, input, series and saved sessions
- `src/photo/`: loading, codecs, orientation and export
- `src/edit/`: the edit model and its pixel operations (color, geometry, crop, retouch)
- `src/markup/`: shapes, pencil and text labels
- `src/ui/`: views, controls and icons
- `native/`: C and Objective-C behind the `photoslop_*` symbols, one file per platform plus shared `formats.c`
- `assets/`: app icon and macOS `Info.plist`

Tests live next to the code they cover, as `<file>_tests.blood`.
