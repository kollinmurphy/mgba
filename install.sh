#!/usr/bin/env bash
# Rebuild mGBA and install it into /Applications (macOS).
# The installed app links against Homebrew libraries, so it only works on this machine.
set -euo pipefail

root="$(cd "$(dirname "$0")" && pwd)"
build="$root/build"
app="$build/qt/mGBA.app"
dest="/Applications/mGBA.app"

if pgrep -x mGBA >/dev/null; then
	echo "mGBA is running. Quit it and try again." >&2
	exit 1
fi

if [ ! -f "$build/CMakeCache.txt" ]; then
	cmake -S "$root" -B "$build" -DCMAKE_BUILD_TYPE=Release
fi
cmake --build "$build" -j "$(sysctl -n hw.ncpu)"

# Sign and verify a staged copy first, so a failure leaves the installed app alone.
stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT
ditto "$app" "$stage/mGBA.app"
codesign --force --deep -s - "$stage/mGBA.app"
codesign --verify --deep --strict "$stage/mGBA.app"

if [ -e "$dest" ]; then
	old="$HOME/.Trash/mGBA-previous-$(date +%Y%m%d-%H%M%S).app"
	mv "$dest" "$old"
	echo "Moved previous app to $old"
fi
ditto "$stage/mGBA.app" "$dest"

echo "Installed $("$dest/Contents/MacOS/mGBA" --version)"
