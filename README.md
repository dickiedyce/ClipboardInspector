# Clipboard Inspector

A lightweight macOS menu bar app that shows exactly what's on your clipboard. Inspect every pasteboard type, preview text and images, and view raw hex dumps — useful for debugging copy/paste workflows.

## Features

- Lives in the menu bar (no Dock icon)
- Shows all pasteboard types for each clipboard item
- Text preview with copy-to-clipboard support
- Hex dump view for binary data
- Image dimension detection
- Property list pretty-printing
- Auto-refreshes on clipboard changes

## Requirements

- macOS 13.0+
- Swift 6.0+ (Swift 6 language mode)

Uses the [HouseStyle](https://github.com/dickiedyce/HouseStyle) design system for
the settings surface and About box.

## Build

```bash
./build.sh
```

This builds a release binary, bundles it into `ClipboardInspector.app`, signs it, and copies it to `/Applications`.

### Code Signing

The build script reads a signing identity from `.build.env` (git-ignored). Create this file with your identity:

```bash
echo 'CODESIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)"' > .build.env
```

If `.build.env` is absent, the app is signed ad-hoc (sufficient for local use).

## License

[MIT](LICENSE)
