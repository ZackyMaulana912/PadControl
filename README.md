# PadControl

A macOS menu bar app that turns the trackpad edges into brightness and volume sliders.

## Status

In development. Brightness and volume work, and the pointer stays still while you slide.

## Gestures

Hold the right Cmd key and use one finger:

| Gesture | Action |
|---|---|
| Slide along the left edge | Brightness |
| Slide along the right edge | Volume |

The trackpad taps once per step and harder at 0 and 100 percent.

## Permission

PadControl needs Accessibility permission to notice the Cmd key. Allow it under System Settings > Privacy & Security > Accessibility, then reopen the app.

## Requirements

- macOS 26 or later
- A Mac with a built-in Force Touch trackpad
- Xcode 26 or later and [XcodeGen](https://github.com/yonaskolb/XcodeGen)

## Build

```bash
xcodegen generate
xcodebuild -project PadControl.xcodeproj -scheme PadControl -configuration Debug -derivedDataPath build build
open build/Build/Products/Debug/PadControl.app
```

## Logs

```bash
log stream --level debug --predicate 'subsystem == "com.zackymaulana.padcontrol"'
```

## Privacy

Touch data is never saved or sent anywhere. The app does not use the network.

PadControl relies on private Apple frameworks, so a macOS update can break it.
