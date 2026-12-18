#!/bin/bash
# Resolve the next fork release tag. Prints the target tag (e.g. v0.7.3.gtk1)
# to stdout, or "none" when there is nothing to publish.
# Inputs: UPSTREAM=owner/repo that we track, REPO=this fork (for tag listing).
set -euo pipefail

# authenticate the API call when a runner token is present (CI); anonymous works
# locally until the shared rate limit is exhausted.
auth=()
if [ -n "${GITHUB_TOKEN:-}" ]; then
  auth=(-H "Authorization: Bearer $GITHUB_TOKEN")
fi
upstream_last="$(curl -fsSL "${auth[@]}" "https://api.github.com/repos/$UPSTREAM/releases/latest" | jq -r .tag_name | sed 's/^v//')"
[ -n "$upstream_last" ] || { echo "none"; exit 0; }

# All existing fork release tags of the v<core>.gtk<n> shape, plus plain vX tags.
tags="$(git ls-remote --tags "${REMOTE:-origin}" 2>/dev/null | sed 's#.*refs/tags/##; s/\^{}$//' | grep -E '^v[0-9]+(\.[0-9]+)*' || true)"

# Highest core version among fork tags.
cur_core=""
for t in $tags; do
  v="${t#v}"
  core="${v%%.gtk*}"
  if [ -n "$core" ] && { [ -z "$cur_core" ] || [ "$(printf '%s\n%s\n' "$cur_core" "$core" | sort -V | tail -1)" = "$core" ]; }; then
    cur_core="$core"
  fi
done

if [ -n "$cur_core" ]; then
  newest="$(printf '%s\n%s\n' "$cur_core" "$upstream_last" | sort -V | tail -1)"
  if [ "$newest" != "$upstream_last" ]; then
    echo "none"
    exit 0
  fi
fi
tag="v${upstream_last}.gtk1"

# Guard: never re-publish an existing tag.
if echo "$tags" | grep -qx "$tag"; then
  echo "none"
  exit 0
fi

echo "$tag"
