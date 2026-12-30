# AndroBar

Android's navigation bar for iOS 15 and later.

<p>
  <img src="Screenshots/home.png" width="240" alt="AndroBar on the Home Screen">
  <img src="Screenshots/app.png" width="240" alt="AndroBar below the Settings app">
  <img src="Screenshots/theme.png" width="240" alt="AndroBar with the Pixel theme and custom colours">
</p>

## Features

- **Back, Home and app switcher buttons.** Back works like it does on Android: it closes the keyboard, goes back a screen, returns to the app that opened this one, then goes Home. It can switch to the last app you used instead, including from the Home Screen.
- **Two quick action buttons** for music controls, the flashlight, Spotlight, opening an app and more.
- **Themes and colours.** Pick a built-in theme or add your own, and set the bar's height and colours.
- **Fits around your apps.** Apps, the Home Screen and the keyboard make room for the bar.
- **Control Center toggle** to show or hide the bar.
- **Blacklist** to hide the bar in the apps you choose.

## Dependencies

- [Comet](https://github.com/ginsudev/Comet) 2.0.1 or later
- GSCore 2.0.4 or later
- PreferenceLoader
- CCSupport

## Building

You'll need [Theos](https://theos.dev), a recent Xcode, the iOS 26.5 SDK in `$THEOS/sdks`, `ldid` and [Shook](https://github.com/ginsudev/Shook), with Comet and GSCore in `$THEOS/lib`.

```bash
make package              # Rootful
make package ROOTLESS=1   # Rootless
```

The build uses the active Xcode. If yours is too old to read the iOS 26.5 SDK, pass an older one, e.g. `TARGET=iphone:clang:16.5:15.0` for Xcode 15.4. Comet and GSCore must have been built with the same Xcode or an older one.
