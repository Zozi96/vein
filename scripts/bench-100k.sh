#!/usr/bin/env bash
# Generates a synthetic 100,000-commit Git repository via git fast-import and measures
# `git log` streaming + parsing timings against Vein's speed targets:
#   - First rows: <= 300 ms
#   - Full history: <= 2,000 ms
#   - Scrolling: 60 fps (measured interactively in Vein on macOS arm64)
set -euo pipefail

COMMITS="${1:-100000}"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/vein-bench-XXXXXX")"
trap 'rm -rf "$TMP"' EXIT

echo "Generating $COMMITS synthetic commits in $TMP ..."
git init -q -b main "$TMP/repo"

python3 - "$COMMITS" <<'PY' | git -C "$TMP/repo" fast-import --quiet
import sys
n = int(sys.argv[1])
ts = 1700000000
for i in range(1, n + 1):
    msg = f"commit {i}\n".encode()
    sys.stdout.buffer.write(
        f"commit refs/heads/main\n"
        f"mark :{i}\n"
        f"committer Bench <bench@vein.local> {ts + i} +0000\n"
        f"data {len(msg)}\n".encode() + msg
    )
    if i > 1:
        sys.stdout.buffer.write(b"from :%d\n" % (i - 1))
    sys.stdout.buffer.write(f"M 100644 inline f.txt\ndata 8\n{i:08d}\n\n".encode())
PY

FMT='--format=%H%x1f%h%x1f%P%x1f%an%x1f%ae%x1f%at%x1f%ad%x1f%D%x1f%s%x1f%b%x1e'

t0=$(python3 -c 'import time; print(int(time.monotonic()*1000))')
git -C "$TMP/repo" log --all --topo-order --date=short -n 100 "$FMT" > /dev/null
t1=$(python3 -c 'import time; print(int(time.monotonic()*1000))')
echo "First 100 rows: $((t1 - t0)) ms (target <= 300 ms)"

t2=$(python3 -c 'import time; print(int(time.monotonic()*1000))')
git -C "$TMP/repo" log --all --topo-order --date=short "$FMT" > /dev/null
t3=$(python3 -c 'import time; print(int(time.monotonic()*1000))')
echo "Full $COMMITS commits: $((t3 - t2)) ms (target <= 2000 ms)"
