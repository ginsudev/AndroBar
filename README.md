# AndroBar

Android's navigation bar for iOS 15 and 16.

## Structure

- `AndroBar/`: the tweak, injected into SpringBoard. Hooks use [Shook](https://github.com/ginsudev/Shook), and the bar is UIKit.
- `AndroBarScreenshots/`: a small tweak for the screenshot editor, which is a separate app (`ScreenshotServicesService`). It reads the bar's height from a Darwin notification that `WindowLayoutManager` publishes.
- `AndroBarApps/`: a small tweak that loads into every app, for what only the app can do. It moves the keyboard above the bar, using the same notification, and goes back inside the app when `BackRequest` asks it to.
- `AndroBarCC/`: a Control Center toggle that shows and hides the bar. It needs CCSupport, and talks to the tweak through `AndroBarTweak`.
- `AndroBarPrefs/`: the preference bundle, built with [Comet](https://github.com/ginsudev/Comet) and GSCore.

Apps end where the bar begins. `AppLayoutManager` shortens each app's scene from SpringBoard. Letterboxed apps and iPad multitasking are left alone. `WindowLayoutManager` does the same for SpringBoard's own windows: the home screen, Control Centre, alerts and screenshot previews.

GSCore's `Ecosystem` lets other tweaks (e.g. Dodo) read AndroBar's height. It relies on the names `AndroBar.dylib` and `com.ginsu.androbar.plist`, and the keys `isEnabled` and `barHeight`, so don't rename them.

## Building

Needs Theos, Xcode 15.4, `ldid`, Shook in `$THEOS/mod/shook`, and Comet 2.0.1+ and GSCore 2.0.4+ in `$THEOS/lib`.

```bash
make package              # Rootful
make package ROOTLESS=1   # Rootless
./release.sh              # Both, release builds
```
