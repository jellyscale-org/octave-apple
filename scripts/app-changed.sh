#!/usr/bin/env bash
# Prints app=false only when every changed file is documentation, so anything
# unfamiliar still builds the app. Usage: app-changed.sh <base commit> <head commit>
set -euo pipefail

base="${1:?usage: app-changed.sh <base commit> <head commit>}"
head="${2:?usage: app-changed.sh <base commit> <head commit>}"

# Renames are listed as a removal and an addition, so moving a source file away counts.
files="$(git diff --name-only --no-renames "$base" "$head" --)"

if [[ -z $files ]]; then
  echo "app=true"
  exit 0
fi

app=false
while IFS= read -r file; do
  case "$file" in
    Sources/* | */Sources/*) app=true ;; # anything in a source folder can ship in the app
    *.md) ;;
    *) app=true ;;
  esac
done <<<"$files"
echo "app=$app"
