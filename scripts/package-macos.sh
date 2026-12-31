#!/usr/bin/env bash
# Builds an un-notarised macOS arm64 .app bundle and release zip for Vein.
# Run on macOS 15+ arm64 with Blood 0.0.28 and Xcode Command Line Tools 16.3+.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

VERSION="${VEIN_VERSION:-0.1.0}"
OUT="target/Vein.app"
ZIP="target/Vein-macos-arm64.zip"

mkdir -p target
blood build vein.main -o target/vein

rm -rf "$OUT" "$ZIP"
mkdir -p "$OUT/Contents/MacOS" "$OUT/Contents/Resources/fonts"
cp target/vein "$OUT/Contents/MacOS/vein"
cp assets/icon.icns "$OUT/Contents/Resources/icon.icns"
cp assets/fonts/* "$OUT/Contents/Resources/fonts/"
cp LICENSE "$OUT/Contents/Resources/LICENSE"

cat > "$OUT/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key>
  <string>Vein</string>
  <key>CFBundleDisplayName</key>
  <string>Vein</string>
  <key>CFBundleIdentifier</key>
  <string>dev.vein.client</string>
  <key>CFBundleVersion</key>
  <string>${VERSION}</string>
  <key>CFBundleShortVersionString</key>
  <string>${VERSION}</string>
  <key>CFBundleExecutable</key>
  <string>vein</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>LSMinimumSystemVersion</key>
  <string>15.0</string>
  <key>NSHighResolutionCapable</key>
  <true/>
  <key>CFBundleIconFile</key>
  <string>icon</string>
</dict>
</plist>
EOF

# Ad-hoc signature so macOS arm64 executes the un-notarised bundle locally.
if command -v codesign >/dev/null 2>&1; then
  codesign --force --deep --sign - "$OUT"
fi

ditto -c -k --keepParent "$OUT" "$ZIP" 2>/dev/null || (cd target && zip -r -q "Vein-macos-arm64.zip" Vein.app)
echo "Packaged: $OUT and $ZIP"
