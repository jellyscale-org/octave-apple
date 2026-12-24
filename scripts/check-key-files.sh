#!/usr/bin/env bash
# Fails when a tracked file is named like a key, signing material or a local env file.
# Checks file names only; it does not scan contents. Usage: check-key-files.sh
set -euo pipefail

# Match bytes, so a name that is not valid UTF-8 cannot slip past.
export LC_ALL=C

env_files='(^|/)\.env(\.[^/]+)?$|(^|/)\.jellyscale\.env$'
keys='\.(p8|p12|pfx|pk8|pem|key|jks|keystore)$'
certificates_and_profiles='\.(cer|crt|der|certSigningRequest|mobileprovision|provisionprofile)$'
# Xcode's account export and macOS keychains both hold private keys.
key_stores='\.(developerprofile|keychain|keychain-db)$'
properties_files='(^|/)(signing[^/]*|[^/]*throwaway[^/]*|local)\.properties$'

# Without -z, git wraps unusual names in quotes and the patterns miss them.
tracked=$(git ls-files -z | tr '\0' '\n')
found=$(grep -iE "$env_files|$keys|$certificates_and_profiles|$key_stores|$properties_files" <<<"$tracked" |
  grep -vE '(^|/)\.env\.example$' || true)

if [[ -n $found ]]; then
  echo "Remove these files from the repository:"
  echo "$found"
  exit 1
fi
