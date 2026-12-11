#!/bin/bash
set -euo pipefail
snapshot=$1
sha=$2
test "$(git -C "$snapshot" rev-parse HEAD)" = "$sha"
case "$sha" in ''|*[!0-9a-f]*) exit 1 ;; esac
test "${#sha}" = 40
test ! -e "$snapshot/.github/workflows"
test ! -e "$snapshot/.citrus"
test ! -e "$snapshot/telenok-config"
test ! -e "$snapshot/third-party/mthell-engine/prebuilt"
cmp .gitmodules "$snapshot/.gitmodules"
diff -u <(git ls-tree -r HEAD | awk '$1 == 160000') \
        <(git -C "$snapshot" ls-tree -r HEAD | awk '$1 == 160000')
jq -e '.api_id == "0" and .api_hash == ("0" * 32) and .team_id == ("0" * 10) and .enable_icloud == false and .enable_siri == false' ci/configuration.json >/dev/null
