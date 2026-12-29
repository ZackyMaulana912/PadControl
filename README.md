# PadControl

A macOS menu bar app that turns the trackpad edges into brightness and volume sliders.

## Status

In development. Gestures, the menu bar item and settings work. Sleep, sound output changes and external displays still need work.

## Gestures

Hold the right Cmd key and use one finger:

| Gesture | Action |
|---|---|
| Slide along the left edge | Brightness |
| Slide along the right edge | Volume |
| Double tap the top right corner | Copy a screenshot to the clipboard |

The trackpad taps once per step and harder at 0 and 100 percent.

## Settings

Click the menu bar icon and choose Settings to pick the Cmd key, send screenshots to a file, turn off the trackpad taps, or change whether PadControl opens at login. A copy in the Applications folder turns on open at login the first time it runs.

## Permission

PadControl needs Accessibility permission to notice the Cmd key and press the screenshot shortcut. Allow it under System Settings > Privacy & Security > Accessibility. The gestures start working right away.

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
