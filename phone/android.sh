#!/usr/bin/env bash
# Builds a game as an app for Android: phone/android.sh examples/hello
# The result is out/phone/NAME-android/NAME.apk. `adb install -r` brings it to a phone or an emulator.
# Needs Blood, Python, the Android SDK and NDK (ANDROID_HOME, ANDROID_NDK_HOME), and Java for the signing tool.
# It is signed with a key for trying things out, made here at the first time. For a store sign it yourself with your own.
# GAME_ABIS says for which processors: arm64-v8a, x86_64 or both, with a comma between them.
set -euo pipefail
game=$(cd "${1:?which game folder?}" && pwd)
here=$(cd "$(dirname "$0")" && pwd)
python=$(command -v python3 || command -v python)
to=$("$python" "$here/app.py" android "$game")
name=$(basename "$game")
tools=$(ls -d "$ANDROID_HOME"/build-tools/* | sort -V | tail -1)
platform=$(ls -d "$ANDROID_HOME"/platforms/android-* | sort -V | tail -1)
cd "$to"
blood pkg lock
abis=${GAME_ABIS:-arm64-v8a}
for abi in ${abis//,/ }; do
  case "$abi" in arm64-v8a) target=android-arm64 ;; x86_64) target=android-x64 ;; *) echo "GAME_ABIS knows arm64-v8a and x86_64, not $abi" >&2; exit 1 ;; esac
  mkdir -p "apk/lib/$abi"
  blood build door --release --emit cdylib --target "$target" -o "apk/lib/$abi/libapp.so"
done
# The few Java classes that reminders and some kits need. Blood writes them, on this computer.
{ read -r classes || true; read -r libs || true; read -r id || true; } < needs.txt
if [ -n "$classes" ]; then
  if [ -z "${BLOOD_CC:-}" ] && ! command -v clang >/dev/null; then export BLOOD_CC=$(ls "$ANDROID_NDK_HOME"/toolchains/llvm/prebuilt/*/bin/clang{,.exe} 2>/dev/null | head -1); fi
  (cd "$here/.." && blood run phone/classes.blood -- "$to/apk/classes.dex" $classes)
fi
if [ -f "$game/icon.png" ]; then
  mkdir -p res/mipmap-xxxhdpi; cp "$game/icon.png" res/mipmap-xxxhdpi/icon.png
  sed -i.old 's/<application /<application android:icon="@mipmap\/icon" /' AndroidManifest.xml; rm AndroidManifest.xml.old
fi
"$tools/aapt2" compile --dir res -o res.zip
# What aapt2 puts together. store.sh takes the same list.
parts=(res.zip)
if [ -n "$libs" ]; then
  # Java libraries of kits. They are kept in GAME_STORE, or in out/phone/libs.
  "$python" -I "$here/libs.py" open "$libs" "${GAME_STORE:-$here/../out/phone/libs}" libs AndroidManifest.xml "$id"
  mkdir -p libs/flat; parts=()
  for res in libs/res/*/; do
    [ -d "$res" ] || continue
    "$tools/aapt2" compile --dir "$res" -o "libs/flat/$(basename "$res").zip"
    parts+=(-R "libs/flat/$(basename "$res").zip")
  done
  # Of two resources with one name the last counts, so those of the game come last.
  parts+=(-R res.zip --auto-add-overlay --output-text-symbols libs/R.txt --proguard libs/manifest.pro)
fi
if [ -d "$game/assets" ]; then parts+=(-A "$game/assets"); fi
printf '%s\n' "${parts[@]}" > parts.txt
"$tools/aapt2" link "${parts[@]}" -I "$platform/android.jar" --manifest AndroidManifest.xml -o raw.apk
if [ -n "$libs" ]; then
  "$python" -I "$here/libs.py" names libs
  # R8 leaves out what nobody calls. Without that, a purchase would bring all of Kotlin along.
  java -cp "$tools/lib/d8.jar" com.android.tools.r8.R8 --release --min-api 28 --lib "$platform/android.jar" --pg-conf libs/rules.pro --pg-conf libs/manifest.pro --output libs/code.zip "@libs/inputs.txt"
  "$python" -I "$here/libs.py" put libs apk
fi
# Not packed: Android maps the library straight out of the app.
(cd apk && zip -q0r ../raw.apk .)
"$tools/zipalign" -f -P 16 4 raw.apk "$name.apk"
key="$here/../out/phone/trial.keystore"
[ -f "$key" ] || keytool -genkeypair -keystore "$key" -storepass android -keypass android -alias trial -dname CN=trial -keyalg RSA -validity 10000 2>/dev/null
signer=$tools/apksigner; [ -f "$signer" ] || signer=$signer.bat
"$signer" sign --ks "$key" --ks-pass pass:android "$name.apk"
rm raw.apk
ls -l "$to/$name.apk"
