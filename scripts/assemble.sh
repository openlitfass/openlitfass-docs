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

# Each older version (out/v<X.Y>/) gets the renderer too, and every folder
# the same list of versions plus its own number, read by assets/docs.js.
latest=$(cat "$root/site/VERSION")
older=$(for dir in "$out"/v[0-9]*; do
  if [ -d "$dir" ]; then echo "${dir##*/v}"; fi
done | sort -rV)
list=$(for v in $older; do printf '"%s",' "$v"; done)
versions() {
  printf '{"current":"%s","latest":"%s","older":[%s]}\n' "$1" "$latest" "${list%,}"
}
versions "$latest" > "$out/versions.json"
for v in $older; do
  cp "$out/markdown-pages.js" "$out/LICENSE-markdown-pages.txt" "$out/v$v/"
  mkdir -p "$out/v$v/assets"
  cp -r "$out/assets/vendor" "$out/v$v/assets/"
  versions "$v" > "$out/v$v/versions.json"
done
echo "assembled $(find "$out" -type f | wc -l | tr -d ' ') files in $out"
