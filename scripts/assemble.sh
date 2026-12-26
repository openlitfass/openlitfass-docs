#!/bin/sh
# Assembles the documentation site: the renderer from a checkout of
# markdown-pages.js plus the content of site/. Used by the Pages workflow
# and by scripts/preview.sh, so the preview matches the published site.
#
#   scripts/assemble.sh <markdown-pages.js checkout> <output directory>
set -eu

renderer=${1:?usage: assemble.sh <renderer checkout> <output dir>}
out=${2:?usage: assemble.sh <renderer checkout> <output dir>}
root=$(cd "$(dirname "$0")/.." && pwd)

if [ ! -f "$renderer/markdown-pages.js" ]; then
  echo "assemble.sh: $renderer/markdown-pages.js not found" >&2
  exit 1
fi

# Empty the directory instead of replacing it, so a running preview server
# that has it mounted keeps seeing the new files.
mkdir -p "$out"
find "$out" -mindepth 1 -delete
# Only the renderer, the libraries it loads from assets/vendor/ (each with
# its licence) and its own licence; its sample pages, styles and README
# would otherwise show up next to ours.
cp "$renderer/markdown-pages.js" "$out/"
cp "$renderer/LICENSE" "$out/LICENSE-markdown-pages.txt"
mkdir -p "$out/assets"
cp -r "$renderer/assets/vendor" "$out/assets/"
cp -r "$root/site/." "$out/"

# Every version folder (out/v<X.Y>/) gets the renderer, the list of versions
# plus its own number, read by assets/docs.js, and all but the latest are kept
# out of search engines. The page at the root leads on to the latest.
latest=$("$root/scripts/version.sh" latest)
preparation=$("$root/scripts/version.sh" preparation)
all=$(for dir in "$out"/v[0-9]*; do echo "${dir##*/v}"; done | sort -rV)
list=$(for v in $all; do printf '"%s",' "$v"; done)
for v in $all; do
  cp "$out/markdown-pages.js" "$out/LICENSE-markdown-pages.txt" "$out/v$v/"
  cp -r "$out/assets/vendor" "$out/v$v/assets/"
  printf '{"current":"%s","latest":"%s","preparation":"%s","versions":[%s]}\n' \
    "$v" "$latest" "$preparation" "${list%,}" > "$out/v$v/versions.json"
  if [ "$v" != "$latest" ]; then
    sed -i 's|<meta charset="utf-8">|&\n\t<meta name="robots" content="noindex">|' "$out/v$v/index.html"
  fi
done
sed -i "s/@LATEST@/$latest/g; s/@PREPARATION@/$preparation/g" "$out/index.html"
# the renderer and its libraries are only needed in the version folders
rm -r "$out/markdown-pages.js" "$out/LICENSE-markdown-pages.txt" "$out/assets"
echo "assembled $(find "$out" -type f | wc -l | tr -d ' ') files in $out"
