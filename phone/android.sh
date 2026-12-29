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
# The few Java classes that a game with reminders needs. Blood writes them, on this computer.
if grep -q 'bone.Notes' AndroidManifest.xml; then
  if [ -z "${BLOOD_CC:-}" ] && ! command -v clang >/dev/null; then export BLOOD_CC=$(ls "$ANDROID_NDK_HOME"/toolchains/llvm/prebuilt/*/bin/clang{,.exe} 2>/dev/null | head -1); fi
  (cd "$here/.." && blood run phone/classes.blood -- "$to/apk/classes.dex")
fi
more=()
if [ -d "$game/assets" ]; then more+=(-A "$game/assets"); fi
if [ -f "$game/icon.png" ]; then
  mkdir -p res/mipmap-xxxhdpi; cp "$game/icon.png" res/mipmap-xxxhdpi/icon.png
  sed -i.old 's/<application /<application android:icon="@mipmap\/icon" /' AndroidManifest.xml; rm AndroidManifest.xml.old
fi
"$tools/aapt2" compile --dir res -o res.zip
"$tools/aapt2" link res.zip ${more[@]+"${more[@]}"} -I "$platform/android.jar" --manifest AndroidManifest.xml -o raw.apk
# Not packed: Android maps the library straight out of the app.
(cd apk && zip -q0r ../raw.apk .)
"$tools/zipalign" -f -P 16 4 raw.apk "$name.apk"
key="$here/../out/phone/trial.keystore"
[ -f "$key" ] || keytool -genkeypair -keystore "$key" -storepass android -keypass android -alias trial -dname CN=trial -keyalg RSA -validity 10000 2>/dev/null
signer=$tools/apksigner; [ -f "$signer" ] || signer=$signer.bat
"$signer" sign --ks "$key" --ks-pass pass:android "$name.apk"
rm raw.apk
ls -l "$to/$name.apk"
