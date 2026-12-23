#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ $# -gt 1 || ( $# -eq 1 && "$1" != usagi && "$1" != hachiware ) ]]; then
    echo "사용법  ./Tools/preview.sh [usagi|hachiware]" >&2
    exit 2
fi
if [[ ! -x .build/render ]]; then
    echo "먼저 ./build.sh를 실행해 주세요." >&2
    exit 1
fi
if ! command -v ffmpeg >/dev/null; then
    echo "미리보기 GIF를 만들려면 ffmpeg가 필요합니다." >&2
    exit 1
fi

work=$(mktemp -d .build/preview.XXXXXX)
trap 'rm -rf "$work"' EXIT
make_gif() {
    local mode="$1" name="$2"
    .build/render "$mode" "$work/$mode"
    ffmpeg -nostdin -hide_banner -loglevel error -framerate 30 -i "$work/$mode/%03d.png" \
        -filter_complex 'fps=20,scale=336:-2:flags=lanczos,split[a][b];[a]palettegen=reserve_transparent=1[p];[b][p]paletteuse=dither=bayer:bayer_scale=4:alpha_threshold=128' \
        -loop 0 "$work/$name.gif"
}

if [[ $# -eq 0 ]]; then
    make_gif frames Chiikawa
    make_gif puppy-frames Gyulmeong
fi
if [[ $# -eq 0 || "$1" == usagi ]]; then
    make_gif usagi-frames Usagi
fi
if [[ $# -eq 0 || "$1" == hachiware ]]; then
    make_gif hachiware-frames Hachiware
fi
mkdir -p Preview
mv "$work"/*.gif Preview/
