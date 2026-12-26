#!/bin/sh
# Starts the docs of a new minor version: copies the folder of the latest one
# to site/v<new>/ and marks it as in preparation in site/versions.json.
#
#   scripts/new-version.sh <new minor version, e.g. 0.17>
set -eu

new=${1:?usage: new-version.sh <new minor version, e.g. 0.17>}
root=$(cd "$(dirname "$0")/.." && pwd)
latest=$("$root/scripts/version.sh" latest)
preparation=$("$root/scripts/version.sh" preparation)

if ! echo "$new" | grep -qE '^[0-9]+\.[0-9]+$'; then
  echo "new-version.sh: '$new' is not a minor version such as 0.17" >&2
  exit 1
fi
if [ -n "$preparation" ]; then
  echo "new-version.sh: $preparation is still in preparation" >&2
  exit 1
fi
if [ -e "$root/site/v$new" ] || [ "$(printf '%s\n%s\n' "$latest" "$new" | sort -V | tail -n 1)" != "$new" ]; then
  echo "new-version.sh: $new is not newer than $latest" >&2
  exit 1
fi

cp -r "$root/site/v$latest" "$root/site/v$new"
printf '{ "latest": "%s", "preparation": "%s" }\n' "$latest" "$new" > "$root/site/versions.json"
"$root/scripts/check-versions.sh"
echo "site/v$new/ is in preparation"
