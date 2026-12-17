#!/bin/bash
set -e

cd "$(dirname "$0")"

echo "Building GLITCH..."

swift build -c release --arch arm64
swift build -c release --arch x86_64

ARM="$(swift build -c release --arch arm64 --show-bin-path)"
INTEL="$(swift build -c release --arch x86_64 --show-bin-path)"

mkdir -p .build/universal

lipo -create "$ARM/GLITCH" "$INTEL/GLITCH" \
    -output .build/universal/GLITCH

BIN=".build/universal"
APP="dist/GLITCH.app"

mkdir -p "$APP/Contents/MacOS"
cp "$BIN/GLITCH" "$APP/Contents/MacOS/GLITCH"

cat > "$APP/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>GLITCH</string>
    <key>CFBundleExecutable</key>
    <string>GLITCH</string>
    <key>CFBundleIdentifier</key>
    <string>com.srinivasagudi.glitch</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
</dict>
</plist>
EOF

chmod +x "$APP/Contents/MacOS/GLITCH"
codesign --force --sign - "$APP"

rm -f dist/GLITCH.zip
ditto -c -k --keepParent "$APP" dist/GLITCH.zip

echo "GLITCH packaged successfully!"
open dist