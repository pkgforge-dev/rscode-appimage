#!/bin/sh

set -eu

ARCH=$(uname -m)

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --noconfirm \
	hyphen-en \
	imagemagick \
	ttf-dejavu

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano webkit2gtk-4.1-mini

# Comment this out if you need an AUR package
#make-aur-package PACKAGENAME

echo "Downloading RSCode..."
echo "---------------------------------------------------------------"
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

case "$ARCH" in
	x86_64)  UPSTREAM_ARCH=x64;;
	aarch64) UPSTREAM_ARCH=arm64;;
	*) echo "Unsupported architecture: $ARCH" >&2; exit 1;;
esac
TARBALL="RSCode-$VERSION-linux-$UPSTREAM_ARCH.tar.gz"
UPSTREAM_URL="https://github.com/rokartur/rscode/releases/download/v$VERSION/$TARBALL"

wget --retry-connrefused --tries=30 -O "/tmp/$TARBALL" "$UPSTREAM_URL"

mkdir -p ./AppDir/bin
tar -xzf "/tmp/$TARBALL" -C ./AppDir/bin --strip-components=1
rm -f "/tmp/$TARBALL"

# Metadata ships inside the archive
mv ./AppDir/bin/com.rokartur.rscode.desktop ./AppDir/
mv ./AppDir/bin/rscode.png ./AppDir/rscode.png
# The upstream 512x512 16-bit PNG is too large for the SquashFS metadata
# sidecar; downscale it so desktop integration and thumbnails still work
magick ./AppDir/rscode.png -resize 256x256 -depth 8 -strip ./AppDir/rscode.png

echo "$VERSION" > ~/version
