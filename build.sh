#!/usr/bin/env bash
set -e

ANDROID_SDK="${ANDROID_HOME:-/usr/local/lib/android/sdk}"
BUILD_TOOLS="$ANDROID_SDK/build-tools/34.0.0"
PLATFORM="$ANDROID_SDK/platforms/android-34/android.jar"

if [ ! -f "$PLATFORM" ]; then
    echo "Android 34 platform bulunamadı: $PLATFORM"
    exit 1
fi

rm -rf build && mkdir -p build/gen build/obj build/apk

echo "[1/4] aapt2 link"
"$BUILD_TOOLS/aapt2" link \
    -o build/apk/base.apk \
    -I "$PLATFORM" \
    --manifest AndroidManifest.xml \
    --java build/gen

echo "[2/4] kotlinc"
kotlinc MainActivity.kt \
    -classpath "$PLATFORM" \
    -d build/obj

echo "[3/4] d8"
"$BUILD_TOOLS/d8" --release \
    --lib "$PLATFORM" \
    --output build/apk \
    build/obj/*.class

echo "[4/4] zipalign + sign"
"$BUILD_TOOLS/zipalign" -f 4 build/apk/base.apk build/apk/aligned.apk

keytool -genkey -v -keystore build/apk/debug.keystore \
    -alias androiddebugkey -storepass android -keypass android \
    -keyalg RSA -keysize 2048 -validity 10000 \
    -dname "CN=Debug, OU=Debug, O=Debug, L=Debug, S=Debug, C=TR" 2>/dev/null

"$BUILD_TOOLS/apksigner" sign \
    --ks build/apk/debug.keystore \
    --ks-pass pass:android \
    --key-pass pass:android \
    --out build/apk/app-debug.apk \
    build/apk/aligned.apk

echo ""
echo "APK hazır: build/apk/app-debug.apk"
