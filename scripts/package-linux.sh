#!/usr/bin/env bash
# Builds a Linux x86-64 release archive for Vein (beta until verified on a real GPU desktop).
# Note: for live GPU window rendering, build on a machine with wgpu-native v29 installed in /usr/local.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

OUT="target/vein-linux-x86_64"
TAR="target/vein-linux-x86_64.tar.gz"

mkdir -p target
blood build vein.main -o target/vein

rm -rf "$OUT" "$TAR"
mkdir -p "$OUT/bin" "$OUT/share/vein/fonts"
cp target/vein "$OUT/bin/vein"
cp assets/fonts/* "$OUT/share/vein/fonts/"
cp assets/icon.svg "$OUT/icon.svg"
cp LICENSE "$OUT/LICENSE"

cat > "$OUT/README.txt" <<'EOF'
Vein (Linux x86-64 beta)
Requires Git 2.43 or newer. Optional: gh CLI for GitHub Pull Requests and Issues.
Run `bin/vein` or `bin/vein /path/to/repo`. Keep `share/` beside `bin/`: it holds the fonts.
Headless self-check: `bin/vein --check`.
For GPU rendering, ensure Vulkan drivers and libwgpu_native.so (v29) are installed.
EOF

tar -C target -czf "$TAR" vein-linux-x86_64
echo "Packaged: $TAR"
