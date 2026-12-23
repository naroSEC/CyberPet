#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

if [[ $# -gt 1 || ( $# -eq 1 && "$1" != --install ) ]]; then
    echo "사용법  ./build.sh [--install]" >&2
    exit 2
fi

# Only replace an existing bundle if it is our own app. Stage each copy on
# the destination volume so an atomic swap leaves the old version intact on failure.
publish_bundle() {
    local staged="$1" target="$2" existing_id
    if [[ -L "$target" ]]; then
        echo "심볼릭 링크를 덮어쓸 수 없습니다. $target" >&2
        exit 1
    fi
    if [[ ! -e "$target" ]]; then
        mv "$staged" "$target"
        return
    fi
    existing_id=$(plutil -extract CFBundleIdentifier raw "$target/Contents/Info.plist" 2>/dev/null || true)
    if [[ "$existing_id" != "$bundle_id" ]]; then
        echo "같은 경로에 다른 앱이나 파일이 있습니다. $target" >&2
        exit 1
    fi
    xcrun swift - "$staged" "$target" <<'SWIFT'
import Darwin
if renamex_np(CommandLine.arguments[1], CommandLine.arguments[2], UInt32(RENAME_SWAP)) != 0 {
    perror("CyberPet 앱 교체 실패")
    exit(1)
}
SWIFT
}

plutil -lint Resources/Info.plist
bundle_id=$(plutil -extract CFBundleIdentifier raw Resources/Info.plist)
mkdir -p .build
work=$(mktemp -d .build/package.XXXXXX)
installation=""
trap 'rm -rf "$work"; if [[ -n "$installation" ]]; then rm -rf "$installation"; fi' EXIT

app="$work/CyberPet.app"
mkdir -p "$app/Contents/"{MacOS,Resources}
cp Resources/Info.plist "$app/Contents/Info.plist"
options=(-swift-version 5 -target "$(uname -m)-apple-macosx13.0")
xcrun swiftc "${options[@]}" -D RENDER_TOOL Sources/*.swift Tools/Render.swift -o .build/render
.build/render icon .build/AppIcon.iconset
iconutil -c icns .build/AppIcon.iconset -o "$app/Contents/Resources/AppIcon.icns"
xcrun swiftc "${options[@]}" -O Sources/*.swift -o "$app/Contents/MacOS/CyberPet"
codesign --force --sign - --timestamp=none "$app"
codesign --verify --strict "$app"
publish_bundle "$app" "$PWD/CyberPet.app"
echo "빌드 완료  $PWD/CyberPet.app"

if [[ "${1:-}" == --install ]]; then
    mkdir -p "$HOME/Applications"
    installation=$(mktemp -d "$HOME/Applications/.cyberpet.XXXXXX")
    ditto CyberPet.app "$installation/CyberPet.app"
    codesign --verify --strict "$installation/CyberPet.app"
    publish_bundle "$installation/CyberPet.app" "$HOME/Applications/CyberPet.app"
    echo "설치 완료  $HOME/Applications/CyberPet.app"
fi
