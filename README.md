# AndroBar

Android's navigation bar for iOS 15 and 16.

## Structure

- `AndroBar/`: the tweak, injected into SpringBoard. Hooks use [Shook](https://github.com/ginsudev/Shook), and the bar is SwiftUI.
- `AndroBarPrefs/`: the preference bundle, built with [Comet](https://github.com/ginsudev/Comet) and GSCore.

GSCore's `Ecosystem` lets other tweaks (e.g. Dodo) read AndroBar's height. It relies on the names `AndroBar.dylib` and `com.ginsu.androbar.plist`, and the keys `isEnabled` and `barHeight`, so don't rename them.

## Building

Needs Theos, Xcode 15.4, `ldid`, Shook in `$THEOS/mod/shook`, and Comet 2.0.1+ and GSCore 2.0.4+ in `$THEOS/lib`.

```bash
make package              # Rootful
make package ROOTLESS=1   # Rootless
./release.sh              # Both, release builds
```
