#!/usr/bin/env bash
# Makes the file that a store wants, from the same game folder:
#   phone/store.sh android examples/hello     out/phone/hello-android/hello.aab for Google Play
#   phone/store.sh iphone examples/hello      on a Mac: an archive for the App Store. With TEAM, ASC_KEY_ID and ASC_ISSUER_ID it is signed and sent to TestFlight
#
# Name, id, version and `build` come from app.json, the icon from icon.png. Raise `build` each time: Google Play refuses a number it has seen. The iPhone gets the time of day by itself.
#
# Android needs what phone/android.sh needs, Java, and Google's bundletool (BUNDLETOOL=.../bundletool.jar, from github.com/google/bundletool/releases). It is signed with your own key:
#   GAME_KEY=my.keystore GAME_KEY_NAME=alias GAME_KEY_PASS=... Without GAME_KEY it stays unsigned. Keep that key safe and out of the project: Google Play knows the game by it.
# The iPhone needs Xcode, a file ~/.appstoreconnect/private_keys/AuthKey_ID.p8 from App Store Connect, and an entry for the app there.
set -euo pipefail
kind=${1:?android or iphone?}
game=$(cd "${2:?which game folder?}" && pwd)
here=$(cd "$(dirname "$0")" && pwd)
short=$(basename "$game")
[ -f "$game/icon.png" ] || { echo "Both stores want an icon: put an icon.png of 1024 by 1024 dots, without see-through parts, into $game" >&2; exit 1; }
grep -qs '"id"' "$game/app.json" || { echo "app.json has to say the id, such as \"com.yourname.$short\". It can never be changed in a store." >&2; exit 1; }

if [ "$kind" = android ]; then
  [ -f "${BUNDLETOOL:-}" ] || { echo "BUNDLETOOL should name Google's bundletool.jar" >&2; exit 1; }
  bash "$here/android.sh" "$game"
  cd "$here/../out/phone/$short-android"
  tools=$(ls -d "$ANDROID_HOME"/build-tools/* | sort -V | tail -1)
  platform=$(ls -d "$ANDROID_HOME"/platforms/android-* | sort -V | tail -1)
  parts=(); while IFS= read -r part; do parts+=("$part"); done < parts.txt
  "$tools/aapt2" link --proto-format "${parts[@]}" -I "$platform/android.jar" --manifest AndroidManifest.xml -o proto.zip
  rm -rf base base.zip "$short.aab"; mkdir -p base/manifest
  (cd base && unzip -q ../proto.zip && mv AndroidManifest.xml manifest/ && cp -R ../apk/lib . && { [ ! -f ../apk/classes.dex ] || { mkdir dex && cp ../apk/classes*.dex dex/; }; } && { [ ! -d ../apk/META-INF ] || { mkdir -p root && cp -R ../apk/META-INF root/; }; } && zip -qr ../base.zip .)
  # Libraries stay unpacked, as in the .apk, and lie at pages of 16 KB.
  echo '{"optimizations":{"uncompressNativeLibraries":{"enabled":true,"alignment":"PAGE_ALIGNMENT_16K"}}}' > bundle.json
  java -jar "$BUNDLETOOL" build-bundle --modules=base.zip --config=bundle.json --output="$short.aab"
  rm -rf base base.zip proto.zip bundle.json
  if [ -n "${GAME_KEY:-}" ]; then jarsigner -keystore "$GAME_KEY" -storepass "${GAME_KEY_PASS:?}" "$short.aab" "${GAME_KEY_NAME:?}" >/dev/null; else echo "not signed: set GAME_KEY, GAME_KEY_NAME and GAME_KEY_PASS"; fi
  ls -l "$PWD/$short.aab"
  exit 0
fi

[ "$kind" = iphone ] || { echo "android or iphone, not $kind" >&2; exit 1; }
bash "$here/iphone.sh" phone "$game"
cd "$here/../out/phone/$short-iphone"
name="$(echo "${short:0:1}" | tr a-z A-Z)${short:1}"
fact() { plutil -extract "$1" raw Info.plist; }
pack=store/$name.xcarchive; rm -rf store; mkdir -p "$pack/Products/Applications"
cp -R "phone/$name.app" "$pack/Products/Applications/"
inside="$pack/Products/Applications/$name.app"
number=$(date -u +%Y%m%d%H%M)   # Apple wants a higher number each time
sdk=$(xcrun --sdk iphoneos --show-sdk-version); sdkb=$(xcrun --sdk iphoneos --show-sdk-build-version)
# What Xcode would add: with what the app was built.
say() { plutil -replace "$1" -"$2" "$3" "$inside/Info.plist"; }
say CFBundleVersion string "$number"
say CFBundleInfoDictionaryVersion string 6.0
say CFBundleDevelopmentRegion string en
say CFBundleSupportedPlatforms json '["iPhoneOS"]'
say DTPlatformName string iphoneos
say DTPlatformVersion string "$sdk"
say DTPlatformBuild string "$sdkb"
say DTSDKName string "iphoneos$sdk"
say DTSDKBuild string "$sdkb"
say DTCompiler string com.apple.compilers.llvm.clang.1_0
say DTXcode string "$(xcodebuild -version | awk 'NR==1{split($2,v,"."); printf "%02d%d%d", v[1], v[2], v[3]}')"
say DTXcodeBuild string "$(xcodebuild -version | awk 'NR==2{print $3}')"
say BuildMachineOSBuild string "$(sw_vers -buildVersion)"
plutil -convert binary1 "$inside/Info.plist"
# Some kits need a right in the signature, such as Game Center. Exporting keeps it when it signs anew.
if [ -s rights.plist ]; then codesign -s - -f --entitlements rights.plist "$inside"; fi
cat > "$pack/Info.plist" <<E
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>ApplicationProperties</key><dict>
<key>ApplicationPath</key><string>Applications/$name.app</string>
<key>Architectures</key><array><string>arm64</string></array>
<key>CFBundleIdentifier</key><string>$(fact CFBundleIdentifier)</string>
<key>CFBundleShortVersionString</key><string>$(fact CFBundleShortVersionString)</string>
<key>CFBundleVersion</key><string>$number</string>
<key>SigningIdentity</key><string></string>
</dict>
<key>ArchiveVersion</key><integer>2</integer>
<key>CreationDate</key><date>$(date -u +%Y-%m-%dT%H:%M:%SZ)</date>
<key>Name</key><string>$name</string>
<key>SchemeName</key><string>$name</string>
</dict></plist>
E
echo "packed $PWD/$pack, build $number"
[ -n "${TEAM:-}" ] || { echo "not signed or sent: set TEAM, ASC_KEY_ID and ASC_ISSUER_ID"; exit 0; }
cat > store/export.plist <<E
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>method</key><string>app-store-connect</string>
<key>destination</key><string>upload</string>
<key>teamID</key><string>$TEAM</string>
<key>signingStyle</key><string>automatic</string>
<key>manageAppVersionAndBuildNumber</key><false/>
</dict></plist>
E
xcodebuild -exportArchive -archivePath "$pack" -exportOptionsPlist store/export.plist -exportPath store/export -allowProvisioningUpdates \
  -authenticationKeyID "${ASC_KEY_ID:?}" -authenticationKeyIssuerID "${ASC_ISSUER_ID:?}" -authenticationKeyPath ~/.appstoreconnect/private_keys/AuthKey_"$ASC_KEY_ID".p8 \
  > store/upload.log 2>&1 || { grep -E "error|Error|FAILED" store/upload.log | cut -c1-500 | head -15; exit 1; }
echo "sent to TestFlight: build $number"
