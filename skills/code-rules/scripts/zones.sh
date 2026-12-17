#!/usr/bin/env bash
# File length zones (code-rules skill): OK up to 100 lines · ALARM 101-149 · BLOCK 150 and more.
# Usage: zones.sh [file ...]    Without arguments (in a git repo): changed and new files.
# Requires: bash and awk (no install; git only in no-argument mode). Exit code 1 when there is a BLOCK.
ALARM=100; CEILING=150

if [ "$#" -eq 0 ]; then
  ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "Give files or run inside a git repo." >&2; exit 2; }
  cd "$ROOT" || exit 2
  G=(git -c core.quotepath=false)   # non-ASCII names (e.g. zamówienia.js) as-is, not "\303\263"
  LIST=$({ "${G[@]}" diff --name-only HEAD 2>/dev/null || "${G[@]}" diff --name-only; "${G[@]}" ls-files --others --exclude-standard; } \
    | sort -u | grep -Ev '(^|/)(node_modules|vendor|dist|build)/|\.min\.|\.map$|[-.]lock(\.json|\.ya?ml)?$')
else
  LIST=$(printf '%s\n' "$@")
fi

ok=0; al=0; bl=0
while IFS= read -r f; do
  [ -n "$f" ] || continue
  [ -f "$f" ] || { printf '%-5s %5s  %s\n' MISS - "$f"; continue; }
  [ -s "$f" ] && ! grep -Iq . "$f" && continue          # skip binary files
  case "$f" in *.svg|*.SVG) continue;; esac              # graphics, not code
  case "$f" in *.md|*.markdown) printf '%-5s %5s  %s\n' DOC - "$f   <- document: outside the zones (split by role)"; continue;; esac
  n=$(awk 'END{print NR}' "$f"); note=""
  if   [ "$n" -ge "$CEILING" ]; then s=BLOCK; bl=$((bl+1)); note="   <- block: split first, only then new code"
  elif [ "$n" -gt "$ALARM" ]; then s=ALARM; al=$((al+1)); note="   <- alarm zone: plan a split (step 1 of the plan)"
  else s=OK; ok=$((ok+1)); fi
  printf '%-5s %5d  %s%s\n' "$s" "$n" "$f" "$note"
done <<< "$LIST"
printf -- '--\nFiles: %d · OK: %d · ALARM: %d · BLOCK: %d\n' $((ok+al+bl)) "$ok" "$al" "$bl"
[ "$bl" -eq 0 ]
