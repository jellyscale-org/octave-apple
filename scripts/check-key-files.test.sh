#!/usr/bin/env bash
# Runs the file-name check for keys against a scratch repository. Usage: check-key-files.test.sh
set -euo pipefail

check="$(cd "$(dirname "$0")" && pwd)/check-key-files.sh"
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT

# The scratch repository takes nothing from the machine's git setup.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1

failed=0
fail() {
  echo "FAIL: $1" >&2
  failed=1
}

# Tracks one empty file, runs the check, then removes the file again.
# Sets `output` to what the check printed and `verdict` to pass or fail.
check_tracked() {
  local file="$1"
  mkdir -p "$(dirname "$file")"
  : >"$file"
  git add -f -- "$file"
  verdict=pass
  output="$("$check" 2>&1)" || verdict=fail
  git rm -qf -- "$file"
}

expect_refused() {
  local file
  for file in "$@"; do
    check_tracked "$file"
    [[ $verdict == fail && $output == *"$file"* ]] || fail "$file must be refused by name, got $verdict: $output"
  done
}

expect_allowed() {
  local file
  for file in "$@"; do
    check_tracked "$file"
    [[ $verdict == pass ]] || fail "$file must be allowed, got: $output"
  done
}

cd "$scratch"
if "$check" >/dev/null 2>&1; then
  fail "a folder that git cannot list must fail the check"
fi
git init -q

# Private keys and identities.
expect_refused AuthKey.p8 identity.p12 identity.pfx key.pk8 key.pem signing.key release.jks release.keystore
# Certificates, requests, profiles and Apple's exports of them.
expect_refused distribution.cer distribution.crt distribution.der request.certSigningRequest
expect_refused app.mobileprovision app.provisionprofile team.developerprofile
expect_refused login.keychain login.keychain-db
# Local settings and environment files.
expect_refused .env app/.env.local .jellyscale.env signing.properties app/local.properties throwaway-key.properties

# Capitals, folders and unusual names hide nothing.
expect_refused AUTHKEY.P8 Identity.P12 request.CERTSIGNINGREQUEST request.certsigningrequest
expect_refused App.MobileProvision .ENV nested/folder/Distribution.CER
expect_refused "Clés de signature.p12" 'say "hello".p8' $'bad-\xff-byte.p12'

expect_allowed .env.example README.md app-tv/Sources/Keychain.swift Sources/Monkey.swift
expect_allowed Octave.xcodeproj/project.pbxproj App.entitlements spec/cases/media-links.json
expect_allowed docs/certificates.md Package.resolved gradle.properties

((failed == 0)) || exit 1
echo "Key file check tests passed."
