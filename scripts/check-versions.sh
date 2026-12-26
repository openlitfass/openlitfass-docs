#!/bin/sh
# Checks site/versions.json and that every version folder site/v<X.Y>/ is
# complete.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
site=$root/site
failed=0
fail() {
  echo "::error::$1" >&2
  failed=1
}
newer() {
  [ "$1" != "$2" ] && [ "$(printf '%s\n%s\n' "$1" "$2" | sort -V | tail -n 1)" = "$1" ]
}

check() {
  dir=$1
  name=${dir#"$root"/}
  for file in index.html README.md header.md footer.md 404.md \
    assets/setup.js assets/docs.js assets/docs.css; do
    [ -f "$dir/$file" ] || fail "$name/$file is missing"
  done
  [ -f "$dir/header.md" ] || return 0
  for page in $(grep -oE '\(\?page=[a-z0-9-]+' "$dir/header.md" | sed 's/.*=//'); do
    [ -f "$dir/pages/$page.md" ] || fail "$name/header.md links to the missing page $page"
  done
}

latest=$("$root/scripts/version.sh" latest)
preparation=$("$root/scripts/version.sh" preparation)
[ -n "$latest" ] || fail "site/versions.json names no latest version"
[ -d "$site/v$latest" ] || fail "the folder of the latest version, site/v$latest, is missing"
if [ -n "$preparation" ]; then
  [ -d "$site/v$preparation" ] || fail "the folder of the version in preparation, site/v$preparation, is missing"
  newer "$preparation" "$latest" || fail "the version in preparation, $preparation, is not newer than $latest"
fi

for dir in "$site"/v[0-9]*; do
  [ -d "$dir" ] || continue
  check "$dir"
  version=${dir##*/v}
  if newer "$version" "$latest" && [ "$version" != "$preparation" ]; then
    fail "site/v$version is newer than the latest version but not in preparation"
  fi
done
exit $failed
