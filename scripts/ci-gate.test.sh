#!/usr/bin/env bash
# Runs the two decisions that let CI skip the macOS build. Usage: ci-gate.test.sh
set -euo pipefail

scripts="$(cd "$(dirname "$0")" && pwd)"
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT

# The scratch repository takes nothing from the machine's git setup.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.invalid
export GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.invalid

failed=0
fail() {
  echo "FAIL: $1" >&2
  failed=1
}

commit() {
  git add -A
  git commit -qm change --allow-empty
}

touch_files() {
  local file
  for file in "$@"; do
    mkdir -p "$(dirname "$file")"
    echo changed >>"$file"
  done
  commit
}

expect_app() {
  local expected="$1" name="$2" base="$3" actual
  actual="$("$scripts/app-changed.sh" "$base" HEAD)" || actual="error"
  [[ $actual == "app=$expected" ]] || fail "$name: wanted app=$expected, got $actual"
}

# One commit that touches the named files.
expect_change() {
  local expected="$1" base
  shift
  base="$(git rev-parse HEAD)"
  touch_files "$@"
  expect_app "$expected" "$*" "$base"
}

cd "$scratch"
git init -q
touch_files app-tv/Sources/Screen.swift

expect_change false README.md
expect_change false app-tv/README.md spec/contract/README.md .github/pull_request_template.md

expect_change true app-tv/Sources/Screen.swift
expect_change true app-tv/scripts/check-release-app.sh
expect_change true Octave.xcodeproj/project.pbxproj
expect_change true Octave.xcodeproj/xcshareddata/xcschemes/OctaveTV.xcscheme
expect_change true mise.toml
expect_change true mise.lock
expect_change true spec/contract/contract.json
expect_change true spec/cases/media-links.json
expect_change true scripts/app-changed.sh
expect_change true .github/workflows/apple-tv.yml
expect_change true Packages/Core/Package.swift
expect_change true app-tv/Sources/Notes.md
expect_change true Sources/Notes.md
expect_change true README.md app-tv/Sources/Screen.swift

base="$(git rev-parse HEAD)"
git mv app-tv/Sources/Screen.swift Screen.md
commit
expect_app true "a source file renamed to Markdown" "$base"

# A push can carry several commits, and any of them may hold the app change.
base="$(git rev-parse HEAD)"
touch_files mise.toml
touch_files README.md
expect_app true "an app change before a docs commit" "$base"

expect_app true "no changed files" HEAD

if "$scripts/app-changed.sh" 0000000000000000000000000000000000000000 HEAD >/dev/null 2>&1; then
  fail "an unknown base commit must fail the check"
fi

# Arguments: path check result, its answer, build result.
expect_verdict() {
  local expected="$1" actual=pass
  shift
  "$scripts/release-app-verdict.sh" "$@" >/dev/null 2>&1 || actual=fail
  [[ $actual == "$expected" ]] || fail "verdict for '$*': wanted $expected, got $actual"
}

expect_verdict pass success true success
expect_verdict pass success false skipped
expect_verdict fail success true failure
expect_verdict fail success true cancelled
expect_verdict fail success true skipped
expect_verdict fail success false failure
expect_verdict fail success false cancelled
expect_verdict fail success "" skipped
expect_verdict fail failure "" skipped
expect_verdict fail cancelled "" skipped
expect_verdict fail failure false skipped

((failed == 0)) || exit 1
echo "CI gate tests passed."
