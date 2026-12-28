#!/usr/bin/env bash
# 不依赖 Gradle：aapt2 + javac + d8 + zipalign + apksigner
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

SDK_ROOT="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-$HOME/android-sdk}}"
BT_VERSION="${BUILD_TOOLS_VERSION:-34.0.0}"
BT="$SDK_ROOT/build-tools/$BT_VERSION"
AJ="$SDK_ROOT/platforms/android-34/android.jar"

if [ ! -x "$BT/aapt2" ] || [ ! -f "$AJ" ]; then
  echo "Android SDK components missing under $SDK_ROOT" >&2
  exit 1
fi

rm -rf build dist
mkdir -p build/gen build/classes build/dex dist

python3 scripts/make_icons.py

"$BT/aapt2" compile --dir app/src/main/res -o build/res.zip
"$BT/aapt2" link \
  -o build/base.apk \
  -I "$AJ" \
  --manifest app/src/main/AndroidManifest.xml \
  -R build/res.zip --auto-add-overlay \
  -A app/src/main/assets \
  --java build/gen \
  --min-sdk-version 24 --target-sdk-version 34

javac -encoding UTF-8 -source 8 -target 8 -bootclasspath "$AJ" \
  -d build/classes \
  build/gen/com/doubao/idvalidator/R.java \
  app/src/main/java/com/doubao/idvalidator/MainActivity.java

"$BT/d8" --lib "$AJ" --min-api 24 --output build/dex \
  build/classes/com/doubao/idvalidator/*.class

(cd build/dex && zip -q -u ../base.apk classes.dex)

"$BT/zipalign" -f -p 4 build/base.apk build/aligned.apk

keytool -genkeypair \
  -keystore build/debug.keystore \
  -storepass android -alias androiddebugkey -keypass android \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -dname "CN=Android Debug,O=Android,C=US" >/dev/null 2>&1

VERSION="$(grep -o 'android:versionName="[^"]*"' app/src/main/AndroidManifest.xml | head -1 | cut -d'"' -f2)"
"$BT/apksigner" sign \
  --ks build/debug.keystore \
  --ks-pass pass:android --key-pass pass:android \
  --ks-key-alias androiddebugkey \
  --out "dist/IdCardValidator-v${VERSION}.apk" build/aligned.apk

"$BT/apksigner" verify --verbose "dist/IdCardValidator-v${VERSION}.apk"
"$BT/aapt" dump badging "dist/IdCardValidator-v${VERSION}.apk" | head -8
ls -lh dist/*.apk
