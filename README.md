# PadControl

A macOS menu bar app that turns the trackpad edges into brightness and volume sliders.

## Gestures

Hold either Cmd key and use one finger:

| Gesture | Action |
|---|---|
| Slide along the left edge | Brightness |
| Slide along the right edge | Volume |
| Double tap the top right corner | Copy a screenshot to the clipboard |

The trackpad taps once per step, and macOS shows its usual brightness or volume indicator.

## Settings

Click the menu bar icon and choose Settings to pick the Cmd key, send screenshots to a file, turn off the trackpad taps, or change whether PadControl opens at login. A copy in the Applications folder turns on open at login the first time it runs.

## Permission

PadControl needs Accessibility permission to notice the Cmd key and press the brightness, volume and screenshot keys. Allow it under System Settings > Privacy & Security > Accessibility. The gestures start working right away.

## Requirements

- macOS 26 or later
- A Mac with a built-in Force Touch trackpad
- Xcode 26 or later and [XcodeGen](https://github.com/yonaskolb/XcodeGen)

## Install

```bash
bash scripts/install.sh
```

This builds the app, copies it to the Applications folder and opens it. macOS asks for Accessibility permission again after every install, because the app is signed locally.

## Limits

- Brightness only covers the built-in display.
- Sound outputs without their own volume control, such as many HDMI displays, cannot be changed. The menu says so when that happens.
- Only the built-in trackpad works.

If the gestures stop working, reset the permission and allow PadControl again:

```bash
tccutil reset Accessibility com.zackymaulana.padcontrol
```

## Logs

```bash
log stream --level debug --predicate 'subsystem == "com.zackymaulana.padcontrol"'
```

## Privacy

Touch data is never saved or sent anywhere. The app does not use the network.

PadControl relies on private Apple frameworks, so a macOS update can break it.
