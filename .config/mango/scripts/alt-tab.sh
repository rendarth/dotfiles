#!/usr/bin/env bash
# Cycle focus across all non-minimized windows on all tags and monitors in MangoWM.
# Usage: alt-tab.sh [next|prev]

set -euo pipefail

dir="${1:-next}"
step=1
[[ "$dir" == "prev" ]] && step=-1

target_id="$(
  mmsg get all-clients | jq -r --argjson step "$step" '
    (.clients // [])
    | map(select(.is_minimized | not))
    | sort_by([.monitor, (.tags[0] // 0), .id])
    | if length < 2 then empty
      else
        (to_entries | map(select(.value.is_focused)) | .[0].key // 0) as $idx
        | .[($idx + $step + length) % length].id
      end
  '
)"

if [[ -n "$target_id" ]]; then
  mmsg dispatch "focusid,${target_id}" >/dev/null
fi
