#!/bin/zsh
set -eu
cd "$(dirname "$0")"
app="${1:-MouseSpaces.app}"
identity="${MOUSESPACES_SIGN_IDENTITY:-}"
if [[ -z "$identity" && -f .signing-identity ]]; then
  identity="$(cat .signing-identity)"
fi
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp Info.plist "$app/Contents/"
cp assets/MouseSpaces.icns LICENSE "$app/Contents/Resources/"
blood build -o "$app/Contents/MacOS/MouseSpaces"
codesign --force --timestamp=none -s "${identity:--}" "$app"
codesign --verify --deep --strict "$app"
