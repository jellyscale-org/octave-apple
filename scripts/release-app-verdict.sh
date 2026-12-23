#!/usr/bin/env bash
# Passes only when the app was built, or rightly not built. Anything else, a
# failed or cancelled job included, fails.
# Usage: release-app-verdict.sh <path check result> <app changed> <build result>
set -euo pipefail

case "${1-} ${2-} ${3-}" in
  "success true success" | "success false skipped") echo "Release app check passed." ;;
  *)
    echo "FAIL: path check '${1-}', app changed '${2-}', build '${3-}'" >&2
    exit 1
    ;;
esac
