#!/bin/sh
# Checks that site/ and every version folder site/v<X.Y>/ are complete.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
site=$root/site
failed=0
fail() {
  echo "::error::$1" >&2
  failed=1
}

check() {
  dir=$1
  name=${dir#"$root"/}
  for file in VERSION index.html README.md header.md footer.md 404.md \
    assets/setup.js assets/docs.js assets/docs.css; do
    [ -f "$dir/$file" ] || fail "$name/$file is missing"
  done
  [ -f "$dir/header.md" ] || return 0
  for page in $(grep -oE '\(\?page=[a-z0-9-]+' "$dir/header.md" | sed 's/.*=//'); do
    [ -f "$dir/pages/$page.md" ] || fail "$name/header.md links to the missing page $page"
  done
}

latest=$(cat "$site/VERSION")
echo "$latest" | grep -qE '^[0-9]+\.[0-9]+$' || fail "site/VERSION is not a minor version: $latest"
check "$site"
if grep -q 'name="robots"' "$site/index.html"; then
  fail "site/index.html keeps the newest version out of search engines"
fi

for dir in "$site"/v[0-9]*; do
  [ -d "$dir" ] || continue
  check "$dir"
  version=${dir##*/v}
  [ "$(cat "$dir/VERSION" 2>/dev/null)" = "$version" ] || fail "site/v$version/VERSION does not say $version"
  if [ "$version" = "$latest" ] || [ "$(printf '%s\n%s\n' "$version" "$latest" | sort -V | tail -n 1)" != "$latest" ]; then
    fail "site/v$version is not older than $latest"
  fi
  grep -q '<meta name="robots" content="noindex">' "$dir/index.html" 2>/dev/null ||
    fail "site/v$version/index.html has no noindex"
done
exit $failed
