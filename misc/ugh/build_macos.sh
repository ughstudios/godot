#!/bin/bash
# Build the ughstudios macOS editor and install it as one shared Godot.app.
#   MOLTENVK=/path/to/MoltenVK.xcframework misc/ugh/build_macos.sh [destination.app]
# Use the static xcframework from the MoltenVK 1.4.2 release.
set -euo pipefail
cd "$(dirname "$0")/../.."
app="${1:-$HOME/Applications/Godot.app}"
: "${MOLTENVK:?set MOLTENVK to the static MoltenVK.xcframework directory}"
export BUILD_NAME=ughstudios
# Homebrew's LLVM cannot build the Metal driver against Apple's SDK.
export PATH="/usr/bin:$PATH"
nice -n 12 ${SCONS:-scons} platform=macos arch=arm64 target=editor debug_symbols=no lto=none \
	vulkan=yes metal=yes use_volk=no vulkan_sdk_path="$MOLTENVK" \
	opengl3=no accesskit=no module_mono_enabled=no "-j${JOBS:-5}"

mkdir -p "$(dirname "$app")"
stage="$(mktemp -d "$(dirname "$app")/.godot-app.XXXXXX")"
trap 'rm -rf "$stage"' EXIT
cp -R misc/dist/macos_tools.app "$stage/Godot.app"
mkdir -p "$stage/Godot.app/Contents/MacOS"
cp bin/godot.macos.editor.arm64 "$stage/Godot.app/Contents/MacOS/Godot"
codesign --force --sign - --entitlements misc/dist/macos/editor.entitlements "$stage/Godot.app"
codesign --verify --strict "$stage/Godot.app"
"$stage/Godot.app/Contents/MacOS/Godot" --version
# Swap only after the new bundle works, and keep the previous one until then.
if [ -e "$app" ]; then mv "$app" "$stage/previous.app"; fi
mv "$stage/Godot.app" "$app"
echo "Installed $app"
