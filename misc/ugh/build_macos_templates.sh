#!/bin/bash
# Build universal macOS export templates and install them for every project.
#   MOLTENVK=/path/to/MoltenVK.xcframework misc/ugh/build_macos_templates.sh
# Unlike the editor build, these keep the OpenGL fallback for older Macs.
set -euo pipefail
cd "$(dirname "$0")/../.."
: "${MOLTENVK:?set MOLTENVK to the static MoltenVK.xcframework directory}"
export BUILD_NAME=ughstudios
# Homebrew's LLVM cannot build the Metal driver against Apple's SDK.
export PATH="/usr/bin:$PATH"
build() {
	nice -n 12 ${SCONS:-scons} platform=macos "arch=$1" "target=$2" debug_symbols=no lto=none \
		vulkan=yes metal=yes use_volk=no vulkan_sdk_path="$MOLTENVK" \
		opengl3=yes accesskit=no module_mono_enabled=no "-j${JOBS:-6}" "${@:3}"
}
if [ $# -gt 0 ]; then build "$@"; exit; fi # Build part of one template: arch target files...

for arch in arm64 x86_64; do
	for target in template_release template_debug; do
		echo "== $target $arch at $(date +%T)"
		build "$arch" "$target"
	done
done

stage="$(mktemp -d bin/.templates.XXXXXX)"
trap 'rm -rf "$stage"' EXIT
cp -R misc/dist/macos_template.app "$stage/"
mkdir -p "$stage/macos_template.app/Contents/MacOS"
for kind in release debug; do
	out="$stage/macos_template.app/Contents/MacOS/godot_macos_$kind.universal"
	lipo -create "bin/godot.macos.template_$kind.arm64" "bin/godot.macos.template_$kind.x86_64" -output "$out"
	lipo "$out" -verify_arch arm64 x86_64
	# Count instead of -q, which would end the pipe early and fail under pipefail.
	[ "$(strings "$out" | grep -cx "$BUILD_NAME")" -gt 0 ]
done
(cd "$stage" && zip -qry macos.zip macos_template.app)

# The version folder is shared with stock Godot, so keep its original templates.
dest="$HOME/Library/Application Support/Godot/export_templates/4.6.2.stable"
mkdir -p "$dest"
if [ -e "$dest/macos.zip" ] && [ ! -e "$dest/macos-official.zip" ]; then
	mv "$dest/macos.zip" "$dest/macos-official.zip"
fi
mv "$stage/macos.zip" "$dest/macos.zip"
echo "Installed $dest/macos.zip"
