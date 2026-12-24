# PadControl

A macOS menu bar app that turns the trackpad edges into brightness and volume sliders.

## Status

Early prototype. The app reads finger positions and vibrates while one finger slides along the left or right edge. It does not change brightness or volume yet.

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
