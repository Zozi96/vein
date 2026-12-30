#!/usr/bin/env bash
# PROTOTYPE. Builds and checks the spike on Ubuntu 24.04 without a GPU or a desktop.
# Installs apt packages, Blood 0.0.28 into ~/.blood and wgpu-native into /usr/local.
# Results go to out/: linux.log, linux-check.png (no window) and linux-window.png (real X11 window).
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p out
exec > >(tee out/linux.log) 2>&1
SUDO=; [ "$(id -u)" = 0 ] || SUDO=sudo
echo "== system: $(. /etc/os-release; echo "$PRETTY_NAME") $(uname -m)"

echo "== packages"
export DEBIAN_FRONTEND=noninteractive
$SUDO apt-get update -qq
$SUDO apt-get install -y -qq --no-install-recommends ca-certificates curl unzip git pkg-config \
  clang-19 lld-19 libwayland-dev libfreetype-dev libharfbuzz-dev libfontconfig-dev \
  libxkbcommon-dev libxcb1-dev libxcb-randr0-dev mesa-vulkan-drivers libvulkan1 \
  fonts-dejavu-core xvfb xauth xdotool xclip x11-xkb-utils x11-utils imagemagick >/dev/null

echo "== blood"
export PATH="$HOME/.blood/bin:$PATH"
if ! blood --version 2>/dev/null | grep -q '0\.0\.28'; then
  t=$(mktemp -d)
  curl -fsSL https://raw.githubusercontent.com/anomalyco/blood/v0.0.28/tools/install/install.sh -o "$t/install.sh"
  sh "$t/install.sh" --version 0.0.28
fi
blood --version

echo "== wgpu-native"
# Must be /usr/local: Blood 0.0.28 refuses headers of a fetched package found anywhere else,
# so the compiler wrapper that pkg/ui's README suggests does not work for an app.
if [ ! -f /usr/local/lib/libwgpu_native.so ]; then
  case "$(uname -m)" in
    x86_64) a=x86_64 h=95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a ;;
    aarch64) a=aarch64 h=015fcdf1dbae82e614a783cc38017e5399ae0927a889fe9b69c9b664bc61b47a ;;
  esac
  t=$(mktemp -d)
  curl -fsSL "https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/wgpu-linux-$a-release.zip" -o "$t/wgpu.zip"
  echo "$h  $t/wgpu.zip" | sha256sum -c -
  unzip -q "$t/wgpu.zip" -d "$t/wgpu"
  $SUDO mkdir -p /usr/local/include/webgpu
  $SUDO cp "$t"/wgpu/include/webgpu/*.h /usr/local/include/webgpu/
  $SUDO cp "$t/wgpu/lib/libwgpu_native.so" /usr/local/lib/
  $SUDO ldconfig
fi
export BLOOD_CC=/usr/lib/llvm-19/bin/clang PATH="/usr/lib/llvm-19/bin:$PATH"

echo "== build"
blood test
blood build spike.main -o spike

echo "== check without a window"
./spike --check out/linux-check.png || true

echo "== real X11 window"
export LANG=C.UTF-8
cat > out/window.sh <<'SH'
set -u
./spike > out/linux-window.log 2>&1 &
app=$!
sleep 4
id=$(xdotool search --name "Vein text prototype" | head -1)
[ -n "$id" ] || { echo "FAIL  no window"; cat out/linux-window.log; kill $app; exit 1; }
echo "PASS  window opened"
clip() { timeout 5 xclip -selection clipboard -o 2>/dev/null; }
same() { if [ "$2" = "$3" ]; then echo "PASS  $1  ($2)"; else echo "FAIL  $1  (got '$2', wanted '$3')"; fi; }
setxkbmap es
eval "$(xdotool getwindowgeometry --shell "$id")"
at() { xdotool mousemove $((X + $1)) $((Y + $2)); sleep 0.2; }
at 60 60; xdotool click 1; sleep 0.3
xdotool key a ntilde o space dead_acute a Return
xdotool type --delay 40 "second line"; sleep 0.5
xdotool key ctrl+a; sleep 0.2; xdotool key ctrl+c; sleep 0.6
same "typed ñ and a dead-key á, two lines, copied" "$(clip | tr '\n' '|')" "año á|second line"
xdotool key Right; printf ' pasted ñ' | xclip -selection clipboard; sleep 0.3
xdotool key ctrl+v; sleep 0.5; xdotool key ctrl+a; sleep 0.2; xdotool key ctrl+c; sleep 0.6
same "pasted from another program" "$(clip | tr '\n' '|')" "año á|second line pasted ñ"
at 130 278; xdotool mousedown 1; sleep 0.2; at 200 298; at 300 318; xdotool mouseup 1; sleep 0.3
xdotool key ctrl+c; sleep 0.6
same "dragged across three diff lines, copied" "$(clip | wc -l | tr -d ' ')" "2"
clip | sed 's/^/      /'; echo
at 300 400; for _ in $(seq 10); do xdotool click 5; done; sleep 0.5
import -window root out/linux-window.png
kill $app
SH
xvfb-run -a -s "-screen 0 1100x800x24" bash out/window.sh
echo "== done: see out/"
