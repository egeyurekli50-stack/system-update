#!/usr/bin/env bash
set -e

echo "[0/6] download android sdk"
mkdir -p ~/sdk/cmdline-tools
cd ~/sdk/cmdline-tools
curl -sSLo cmdline.zip https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip
unzip -q cmdline.zip
mv cmdline-tools latest
export ANDROID_HOME=$HOME/sdk
export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"

echo "[1/6] install platform + build-tools"
yes | sdkmanager --licenses > /dev/null 2>&1 || true
sdkmanager "platforms;android-34" "build-tools;34.0.0" > /dev/null

echo "[2/6] install kotlin"
curl -sSL https://github.com/JetBrains/kotlin/releases/download/v1.9.24/kotlin-compiler-1.9.24.zip -o /tmp/kotlin.zip
unzip -q /tmp/kotlin.zip -d /tmp
export PATH="/tmp/kotlinc/bin:$PATH"

BUILD_TOOLS="$ANDROID_HOME/build-tools/34.0.0"
PLATFORM="$ANDROID_HOME/platforms/android-34/android.jar"

cd "$GITHUB_WORKSPACE"
rm -rf build && mkdir -p build/gen build/obj build/dex build/apk

echo "[3/6] aapt2 link"
"$BUILD_TOOLS/aapt2" link \
    -o build/apk/base.apk \
    -I "$PLATFORM" \
    --manifest AndroidManifest.xml \
    --java build/gen

echo "[4/6] kotlinc"
kotlinc MainActivity.kt -classpath "$PLATFORM" -d build/obj

echo "[5/6] d8"
"$BUILD_TOOLS/d8" --release \
    --lib "$PLATFORM" \
    --output build/dex \
    build/obj/com/seyit/launcher/*.class

echo "[6/6] add classes.dex + zipalign + sign"
cd build/dex
zip -q ../apk/base.apk classes.dex
cd "$GITHUB_WORKSPACE"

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

ls -lh build/apk/app-debug.apk
echo ""
echo "APK hazır: build/apk/app-debug.apk"
