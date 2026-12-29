#!/bin/bash
# On a Mac: builds a game as an app for the simulator (sim) or a real iPhone (phone). There is no Xcode project.
#   phone/iphone.sh sim examples/hello        makes out/phone/hello-iphone/sim/Hello.app
#   xcrun simctl install booted THAT.app && xcrun simctl launch booted com.example.examplehello
# Needs Blood and Xcode. A real iPhone wants the app signed with your own certificate, which this does not do.
set -eu
kind=${1:-sim}
game=$(cd "${2:?which game folder?}" && pwd)
here=$(cd "$(dirname "$0")" && pwd)
to=$(python3 "$here/app.py" iphone "$game")
name=$(basename "$game"); name="$(echo "${name:0:1}" | tr a-z A-Z)${name:1}"
if [ "$kind" = sim ]; then sdk=iphonesimulator; target=ios-sim-arm64; triple=arm64-apple-ios17.4-simulator
else sdk=iphoneos; target=ios-arm64; triple=arm64-apple-ios17.4; fi
export BLOOD_IOS_SDK=$(xcrun --sdk iphoneos --show-sdk-path) BLOOD_IOS_SIMULATOR_SDK=$(xcrun --sdk iphonesimulator --show-sdk-path)
export BLOOD_CC=$(xcrun -f clang)
cd "$to"
blood pkg lock >/dev/null
out=$kind/$name.app
# In the simulator rights stand in the program itself, on a phone in its signature: see store.sh.
rights=(); if [ "$kind" = sim ] && [ -s rights.plist ]; then rights=(-Wl,-sectcreate,__TEXT,__entitlements,rights.plist); fi
mkdir -p "$out"
blood build door --release --emit staticlib --target "$target" -o "$kind/libgame.a"
xcrun --sdk $sdk clang -target $triple -isysroot "$(xcrun --sdk $sdk --show-sdk-path)" "$kind/libgame.a" -o "$out/Game" -Wl,-e,_game_main -Wl,-dead_strip -Wl,-exported_symbol,_blood_last_trap_msg -Wl,-u,_blood_last_trap_msg \
  -framework UIKit -framework Foundation -framework QuartzCore -framework CoreGraphics -framework CoreText -framework Metal \
  -framework AudioToolbox -framework AVFAudio -framework CoreMotion -framework UserNotifications $(tr '\n' ' ' < frameworks.txt) ${rights[@]+"${rights[@]}"} -lobjc
strip -Sx "$out/Game"
cp Info.plist PrivacyInfo.xcprivacy "$out/"
if [ -d "$game/assets" ]; then cp -R "$game/assets/." "$out/"; fi
# The icon, when the game has an icon.png of 1024 by 1024.
if [ -f "$game/icon.png" ]; then
  set_=$kind/Icon.xcassets/AppIcon.appiconset; mkdir -p $set_; cp "$game/icon.png" $set_/icon.png
  echo '{"images":[{"filename":"icon.png","idiom":"universal","platform":"ios","size":"1024x1024"}],"info":{"author":"xcode","version":1}}' > $set_/Contents.json
  xcrun actool $kind/Icon.xcassets --compile "$out" --platform $sdk --minimum-deployment-target 17.4 --target-device iphone --target-device ipad --app-icon AppIcon \
    --output-partial-info-plist $kind/icon.plist >/dev/null
  /usr/libexec/PlistBuddy -c "Merge $kind/icon.plist" "$out/Info.plist"
fi
if [ "$kind" = sim ]; then codesign -s - -f "$out" 2>/dev/null; fi
echo "$to/$out"
