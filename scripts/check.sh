#!/usr/bin/env bash
# Checks the repo is in good shape:
#   1. every Maestro flow under tests/ passes `maestro check-syntax`
#   2. every relative link in a Markdown file points to a file that exists
# Exit 0 = all good. Exit 1 = something to fix (each problem is printed).
#
# Run from anywhere: scripts/check.sh

set -uo pipefail
cd "$(dirname "$0")/.."

problems=0

echo "1. Maestro syntax"
# config.yaml is Maestro's folder config, not a flow, so it is skipped.
while IFS= read -r flow; do
  if out=$(maestro check-syntax "$flow" 2>&1); then
    echo "   ok    $flow"
  else
    echo "   FAIL  $flow"
    echo "$out" | sed 's/^/         /'
    problems=$((problems + 1))
  fi
done < <(find tests -name '*.yaml' ! -name 'config.yaml' | sort)

echo "2. Links in Markdown files"
while IFS= read -r md; do
  dir=$(dirname "$md")
  # Every ](target) in the file; web links and in-page anchors are skipped.
  while IFS= read -r target; do
    case "$target" in
      http://* | https://* | mailto:* | '#'*) continue ;;
    esac
    path="${target%%#*}"
    if [ ! -e "$dir/$path" ]; then
      echo "   BROKEN  $md -> $target"
      problems=$((problems + 1))
    fi
  done < <(grep -oE '\]\([^)]+\)' "$md" | sed -E 's/^\]\(//; s/\)$//')
done < <(find . -name '*.md' ! -path './.git/*' | sort)

if [ "$problems" -eq 0 ]; then
  echo "All good."
  exit 0
fi
echo "$problems problem(s) found."
exit 1
