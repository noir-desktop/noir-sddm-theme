#!/usr/bin/env bash
# Render every wallpaper plus the solid fallback and count distinct renders.
# Usage: tests/render_all.sh
#
# For each of the 9 names (and then a missing file) it writes
# theme.conf.user, captures with tests/render.sh and finally removes
# theme.conf.user, even if a capture fails. Only the top-left 20% by 20%
# of each capture is hashed, so the clock does not affect the comparison.
# Prints "distinct renders: <N>". Aborts without touching anything when a
# theme.conf.user already exists.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
theme="$(dirname "$here")"
user_conf="$theme/theme.conf.user"

if [ -e "$user_conf" ]; then
    echo "render_all.sh: $user_conf already exists, aborting" >&2
    exit 1
fi

outdir="$(mktemp -d)"
trap 'rm -f "$user_conf"' EXIT

names="noir-arcs.png noir-blocks.png noir-cubes.png noir-halftone.png noir-hatch.png noir-honeycomb.png noir-orbits.png noir-tri.png noir-waves.png missing.png"

i=0
for name in $names; do
    i=$((i + 1))
    printf '[General]\nBackground=%s\n' "$name" > "$user_conf"
    "$here/render.sh" "$outdir/$i.png" >/dev/null
done
rm -f "$user_conf"
trap - EXIT

hashes="$(for png in "$outdir"/*.png; do
    magick "$png" -crop 20%x20%+0+0 +repage -depth 8 rgb:- | md5sum | cut -d' ' -f1
done | sort -u | wc -l)"
rm -rf "$outdir"

echo "distinct renders: $hashes"
