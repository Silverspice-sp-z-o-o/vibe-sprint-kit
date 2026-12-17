#!/usr/bin/env bash
# Length audit of files changed since a base (code-rules: OK up to 100 lines · ALARM 101-149 · BLOCK from 150). Requires: bash, git, awk (no install).
# Usage: length-audit.sh <base: commit|tag> '<glob(s), space-separated, e.g. *.kt or "*.js *.css">' [alarm=100] [ceiling=150]
# Output: files in the alarm and block zones (zone, line count, path) and a percentage; exit code 0 (non-blocking gate); 2 = unknown base.
# Thresholds match the code-rules skill (references/limits-and-splitting.md). The script is self-contained on purpose — no dependency on other skills.
set -euo pipefail
BASE="${1:?give the base (commit or tag of the previous checkpoint)}"; GLOB="${2:?give a file glob}"; ALARM="${3:-100}"; CEILING="${4:-150}"
cd "$(git rev-parse --show-toplevel)"
git rev-parse -q --verify "$BASE^{commit}" >/dev/null || { echo "Unknown base: $BASE (no such commit or tag)" >&2; exit 2; }
G=(git -c core.quotepath=false)   # non-ASCII names as-is, not quoted
read -r -a GLOBS <<< "$GLOB"
TOTAL=0; ALARMED=0; BLOCKED=0
while IFS= read -r f; do
  [ -f "$f" ] || continue
  TOTAL=$((TOTAL + 1))
  n=$(awk 'END{print NR}' "$f")
  if [ "$n" -ge "$CEILING" ]; then BLOCKED=$((BLOCKED + 1)); printf '  BLOCK  %5d  %s\n' "$n" "$f"
  elif [ "$n" -gt "$ALARM" ]; then ALARMED=$((ALARMED + 1)); printf '  ALARM  %5d  %s\n' "$n" "$f"; fi
done < <({ "${G[@]}" diff --name-only "$BASE" HEAD -- "${GLOBS[@]}"; "${G[@]}" diff --name-only -- "${GLOBS[@]}"; "${G[@]}" ls-files --others --exclude-standard -- "${GLOBS[@]}"; } | sort -u)
PCT=0; [ "$TOTAL" -gt 0 ] && PCT=$((100 * (ALARMED + BLOCKED) / TOTAL))
echo "Files: $TOTAL · alarm zone ($((ALARM + 1))-$((CEILING - 1))): $ALARMED · block (from $CEILING): $BLOCKED · over alarm: $PCT%"
