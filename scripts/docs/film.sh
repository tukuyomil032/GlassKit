#!/usr/bin/env bash
# Films the examples into docs/images: film.sh [name...] (all without a name).
# They play behind the windows in use and leave the focus alone. Needs the
# Screen Recording permission, ffmpeg, webp (img2webp, cwebp) and uv.
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.."
package="$PWD/Examples"
images="$PWD/docs/images"
swift build -c release --package-path "$package"
app="$(swift build -c release --package-path "$package" --show-bin-path)/$(basename "$package"/Sources/*)"
[[ $# -gt 0 ]] || { while read -r name _; do set -- "$@" "$name"; done < <("$app"); }
mkdir -p "$images"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

for name in "$@"; do
    # macOS sometimes sends black pictures; such a film is made again.
    for _ in 1 2 3 4 5; do
        report="$("$app" "$name" --out "$work/$name")"
        echo "$report"
        [[ $report == *BLANK* ]] || break
    done
    [[ $report != *BLANK* ]]
    [[ $report != *MISSING* ]]
    rm -f "$images/$name".{png,webp}
    if [[ -f "$work/$name.png" ]]; then
        cwebp -quiet -q 92 "$work/$name.png" -o "$images/$name.webp"
        continue
    fi
    mkdir "$work/raw" "$work/clean"
    ffmpeg -nostdin -v error -i "$work/$name.mov" -vf fps=30 "$work/raw/%04d.png"
    uv run -q --no-project --with pillow --with numpy python scripts/docs/clean.py "$work/raw" "$work/clean"
    img2webp -loop 0 -kmin 0 -kmax 0 -lossy -q 85 -m 4 -d 33 "$work"/clean/*.png -o "$images/$name.webp" >/dev/null
    rm -r "$work/raw" "$work/clean"
done
