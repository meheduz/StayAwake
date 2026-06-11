# StayAwake

<img src="docs/icon.png" width="128" align="right" alt="StayAwake icon">

A tiny macOS menu bar app that keeps your display awake. No Dock icon, no windows — just a moon that turns into a sun.

- **One-click toggle** — moon 🌙 (idle) becomes sun ☀️ (display stays awake)
- **Does it properly** — uses an IOKit power assertion (`kIOPMAssertionTypeNoDisplaySleep`), not mouse-jiggling hacks
- **Cleans up after itself** — the assertion is released when you toggle off or quit
- **Zero dependencies** — three Swift files, no Xcode project required

## Install

Requires macOS 12+ and the Xcode Command Line Tools (`xcode-select --install`).

```bash
git clone https://github.com/meheduz/StayAwake.git
cd StayAwake
./build.sh
cp -R build/StayAwake.app /Applications/
open /Applications/StayAwake.app
```

To launch it automatically at login: **System Settings → General → Login Items & Extensions → Open at Login → + → StayAwake**.

## Usage

Click the moon icon in the menu bar and choose **Enable keep awake** (⌘K while the menu is open). The icon switches to a sun while active. Toggle again to disable, or **Quit** (⌘Q) to exit — either way the power assertion is released.

You can verify the assertion is live with:

```bash
pmset -g assertions | grep StayAwake
```

## How it works

| File | Purpose |
| --- | --- |
| `StayAwakeApp.swift` | SwiftUI entry point; wires up the AppDelegate via `@NSApplicationDelegateAdaptor` |
| `AppDelegate.swift` | Creates the `NSStatusItem`, builds the AppKit menu, handles the toggle |
| `WakeLock.swift` | Wraps `IOPMAssertionCreateWithName` / `IOPMAssertionRelease`; releases in `deinit` |

The app is menu-bar-only (`LSUIElement` in `Info.plist`), so it never appears in the Dock or ⌘-Tab switcher.

The app icon is generated programmatically — see `make-icon.swift`:

```bash
swift make-icon.swift build/icon_1024.png
```

## License

[MIT](LICENSE)
