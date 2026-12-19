#!/bin/sh

set -eu

ARCH=$(uname -m)

# Resolve the upstream RSCode version: use VERSION when provided by CI,
# otherwise query the latest stable release from GitHub.
if [ -z "${VERSION:-}" ]; then
	if [ -n "${GITHUB_TOKEN:-}" ]; then
		_tag=$(curl -fsSL \
			-H "Authorization: Bearer $GITHUB_TOKEN" \
			-H "Accept: application/vnd.github+json" \
			https://api.github.com/repos/rokartur/rscode/releases/latest \
			| jq -r '.tag_name')
	else
		_tag=$(curl -fsSL \
			-H "Accept: application/vnd.github+json" \
			https://api.github.com/repos/rokartur/rscode/releases/latest \
			| jq -r '.tag_name')
	fi
	VERSION=${_tag#v}
fi
if [ -z "${VERSION:-}" ] || [ "$VERSION" = "null" ]; then
	echo "ERROR: Could not resolve upstream RSCode version" >&2
	exit 1
fi
VERSION=${VERSION#v}
export ARCH VERSION
export OUTPATH=./dist
export OUTNAME=RSCode-"$VERSION"-linux-"$ARCH".AppImage
export ADD_HOOKS="self-updater.hook"
REPO=${GITHUB_REPOSITORY:-psadi/rscode-appimage}
export UPINFO=${UPINFO:-"gh-releases-zsync|${REPO%/*}|${REPO#*/}|latest|*$ARCH.AppImage.zsync"}

# Fetch the prebuilt upstream Linux archive and its metadata
case "$ARCH" in
	x86_64)  UPSTREAM_ARCH=x64;;
	aarch64) UPSTREAM_ARCH=arm64;;
	*) echo "Unsupported architecture: $ARCH" >&2; exit 1;;
esac
UPSTREAM_URL="https://github.com/rokartur/rscode/releases/download/v$VERSION"
TARBALL="RSCode-$VERSION-linux-$UPSTREAM_ARCH.tar.gz"
if [ ! -f "$TARBALL" ]; then
	wget --retry-connrefused --tries=3 -O "$TARBALL" "$UPSTREAM_URL/$TARBALL"
fi

# RSCode is a prebuilt non-FHS tarball, so extract the whole tree into bin
APPDIR=${APPDIR:-$PWD/AppDir}
mkdir -p "$APPDIR"/bin
tar -xzf "$TARBALL" -C "$APPDIR"/bin --strip-components=1

# Metadata ships inside the archive
mv "$APPDIR"/bin/com.rokartur.rscode.desktop "$APPDIR"/
mv "$APPDIR"/bin/rscode.png "$APPDIR"/rscode.png
# The upstream 512x512 16-bit PNG is too large for the SquashFS metadata
# sidecar; downscale it so desktop integration and thumbnails still work
magick "$APPDIR"/rscode.png -resize 256x256 -depth 8 -strip "$APPDIR"/rscode.png

# Deploy dependencies
quick-sharun ./AppDir/bin/*

# Additional changes can be done in between here
# Fontconfig reads AppDir/etc/fonts/fonts.conf, which only lists host font
# directories. Add the fonts quick-sharun copied into AppDir/share/fonts and
# point fontconfig at that config so it works without host fonts.
if [ -f "$APPDIR"/etc/fonts/fonts.conf ]; then
	sed -i '/^<fontconfig>$/a\	<dir prefix="relative">../../share/fonts</dir>' \
		"$APPDIR"/etc/fonts/fonts.conf
	echo 'FONTCONFIG_FILE=${SHARUN_DIR}/etc/fonts/fonts.conf' >> "$APPDIR"/.env
fi

# Turn AppDir into AppImage
quick-sharun --make-appimage

# Full test under Xvfb needs llvmpipe, which debloated Mesa omits;
# use --simple-test for loader checks instead
quick-sharun --simple-test ./dist/*.AppImage
