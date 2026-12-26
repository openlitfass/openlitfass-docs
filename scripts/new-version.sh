#!/bin/sh
# Release step: keeps the docs of the version that is being replaced.
# Copies site/ into site/v<old>/ and sets site/VERSION to the new version.
# Run it on main before the docs of the new release are merged.
#
#   scripts/new-version.sh <new minor version, e.g. 0.16>
set -eu

new=${1:?usage: new-version.sh <new minor version, e.g. 0.16>}
root=$(cd "$(dirname "$0")/.." && pwd)
site=$root/site
old=$(cat "$site/VERSION")

if ! echo "$new" | grep -qE '^[0-9]+\.[0-9]+$'; then
  echo "new-version.sh: '$new' is not a minor version such as 0.16" >&2
  exit 1
fi
if [ "$new" = "$old" ] || [ "$(printf '%s\n%s\n' "$old" "$new" | sort -V | tail -n 1)" != "$new" ]; then
  echo "new-version.sh: $new is not newer than $old" >&2
  exit 1
fi
copy=$site/v$old
if [ -e "$copy" ]; then
  echo "new-version.sh: $copy exists already" >&2
  exit 1
fi

mkdir "$copy"
for entry in "$site"/*; do
  case ${entry##*/} in
    v[0-9]*) ;;
    # GitHub Pages only uses the 404.html at the root
    404.html) ;;
    *) cp -r "$entry" "$copy/" ;;
  esac
done
# older versions stay out of search engines
sed 's|<meta charset="utf-8">|&\n\t<meta name="robots" content="noindex">|' "$site/index.html" > "$copy/index.html"
echo "$new" > "$site/VERSION"

"$root/scripts/check-versions.sh"
echo "kept version $old in site/v$old/; site/ is now version $new"
