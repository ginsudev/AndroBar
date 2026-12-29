# AndroBar

Android's navigation bar for iOS 15 and 16.

<p>
  <img src="Screenshots/home.png" width="240" alt="AndroBar on the Home Screen">
  <img src="Screenshots/app.png" width="240" alt="AndroBar below the Settings app">
  <img src="Screenshots/theme.png" width="240" alt="AndroBar with the Pixel theme and custom colours">
</p>

## Features

- **Back, Home and app switcher buttons.** Back works like it does on Android: it closes the keyboard, goes back a screen, returns to the app that opened this one, then goes Home.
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

You'll need [Theos](https://theos.dev), Xcode 15.4, `ldid` and [Shook](https://github.com/ginsudev/Shook), with Comet and GSCore in `$THEOS/lib`.

```bash
make package              # Rootful
make package ROOTLESS=1   # Rootless
```
