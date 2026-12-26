#!/bin/sh
# Prints "latest" or "preparation" of site/versions.json; nothing for null.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
sed -n "s/.*\"${1:?usage: version.sh latest|preparation}\": *\"\([0-9.]*\)\".*/\1/p" "$root/site/versions.json"
