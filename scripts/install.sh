#!/bin/bash
# Builds PadControl and installs it in the Applications folder.
set -euo pipefail
cd "$(dirname "$0")/.."

xcodegen generate --quiet
xcodebuild -project PadControl.xcodeproj -scheme PadControl -configuration Release \
  -derivedDataPath build -quiet build

pkill -x PadControl || true
rm -rf /Applications/PadControl.app
ditto build/Build/Products/Release/PadControl.app /Applications/PadControl.app

# Every build gets a new local signature, so macOS has to ask for permission again.
tccutil reset Accessibility com.zackymaulana.padcontrol
open /Applications/PadControl.app
