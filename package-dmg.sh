#!/bin/zsh
# Build a standalone ad hoc distribution without replacing a local install.
set -euo pipefail
cd "${0:A:h}"
version=$(plutil -extract CFBundleShortVersionString raw Info.plist)
[[ "$version" == <->.<->.<-> ]] || exit 1
grep -Fqx "    version: \"$version\"" package.blood || { echo "Package version mismatch" >&2; exit 1; }
name="MouseSpaces-$version-arm64.dmg"
mkdir -p dist
[[ ! -e dist/$name && ! -e dist/$name.sha256 ]] || { echo "Archive the existing $name and checksum first." >&2; exit 1; }
work=$(mktemp -d "$PWD/dist/.package.XXXXXXXX")
mountpoint="$work/mounted"
mounted=0
cleanup() {
  if (( mounted )); then
    hdiutil detach "$mountpoint" || return 1
  fi
  rm -rf -- "$work"
}
trap cleanup EXIT
stage="$work/contents"
app="$stage/MouseSpaces.app"
image="$work/$name"
blood test --engine native
blood check
blood lint
MOUSESPACES_SIGN_IDENTITY=- ./build.sh "$app"
binary=Contents/MacOS/MouseSpaces
[[ $(lipo -archs "$app/$binary") == arm64 ]]
[[ $(otool -l "$app/$binary" | awk '$1 == "minos" {print $2}') == "$(plutil -extract LSMinimumSystemVersion raw Info.plist)" ]]
ln -s /Applications "$stage/Applications"
help_text=$(diskutil image create from --help 2>&1 || true)
if [[ "$help_text" == *--volumeName* ]]; then
  diskutil image create from --format ULFO --volumeName MouseSpaces "$stage" "$image"
else
  hdiutil create -fs APFS -format ULFO -volname MouseSpaces -srcfolder "$stage" "$image"
fi
hdiutil verify "$image" -quiet
hdiutil attach -readonly -nobrowse -mountpoint "$mountpoint" "$image"
mounted=1
[[ $(readlink "$mountpoint/Applications") == /Applications ]]
ditto "$mountpoint/MouseSpaces.app" "$work/MouseSpaces.app"
codesign --verify --deep --strict "$work/MouseSpaces.app"
cmp "$app/$binary" "$work/MouseSpaces.app/$binary"
hdiutil detach "$mountpoint"
mounted=0
(cd "$work" && shasum -a 256 "$name" > "$name.sha256")
mv "$image" "$image.sha256" dist/
cat "dist/$name.sha256"
