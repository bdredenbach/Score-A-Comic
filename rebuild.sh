#!/usr/bin/env bash
# Run from a full Git clone. All writes go to a new directory or normal tool caches.
set -euo pipefail
cd "$(dirname "$0")"
base=66f7dc017f9c9f17d82615b7e142834a2cff474a
expected_tree=cda0d2c7b3143737b2fd9d0d6e2cb0c475f65676
case "${1:-check}" in
  check) [[ $# -le 1 ]] || exit 2 ;;
  build) [[ $# -eq 2 && -n "$2" ]] || { echo "Pass a new output directory" >&2; exit 2; } ;;
  *) echo "Usage: bash rebuild.sh [check | build NEW_DIRECTORY]" >&2; exit 2 ;;
esac
actual=$(git rev-parse --verify "$base^{tree}")
[[ "$actual" == "$expected_tree" ]] || { echo "Source tree mismatch" >&2; exit 1; }
git fsck --full --no-dangling "$base"
for file in 'index.html' \
            'sw.js' \
            'manifest.json'
do
  [[ "$(git cat-file -t "$base:$file")" == blob && "$(git cat-file -s "$base:$file")" -gt 0 ]] || {
    echo "Required file missing or empty: $file" >&2
    exit 1
  }
done
echo "Verified pinned Git source for Score-A-Comic at $base"
[[ "${1:-check}" == build ]] || exit 0
out=$2
[[ "$out" == /* ]] || out="$PWD/$out"
mkdir -- "$out"
git archive --format=tar "$base" | tar -xf - -C "$out"
cd "$out"
python3 - <<'PY'
from pathlib import Path
from html.parser import HTMLParser
from urllib.parse import urlsplit, unquote
class Check(HTMLParser):
    def handle_starttag(self, tag, attrs):
        if tag not in ("script","link","img","source"):
            return
        a = dict(attrs)
        u = urlsplit(a.get("src") or a.get("href") or "")
        if u.path and not (u.scheme or u.netloc):
            path = Path(unquote(u.path).lstrip("/"))
            if not path.is_file():
                raise SystemExit(f"Missing local asset {path}")
Check().feed(Path("index.html").read_text(encoding="utf-8-sig"))
print("Checked the local assets referenced by index.html")
PY
test -s sw.js
printf '%s\n' 'Preview this directory with python3 -m http.server 8000 --bind 127.0.0.1'
echo "Recovery output: $PWD"
