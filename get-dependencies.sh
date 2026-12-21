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
case "$ARCH" in
	x86_64)  farch=x64;;
	aarch64) farch=arm64;;
	*) echo "Unsupported architecture: $ARCH" >&2; exit 1;;
esac

if [ -n "${GITHUB_TOKEN:-}" ]; then
	TARBALL_LINK=$(wget --retry-connrefused --tries=30 -qO- \
		--header="Authorization: Bearer $GITHUB_TOKEN" \
		https://api.github.com/repos/rokartur/rscode/releases/latest \
		| sed 's/[()",{} ]/\n/g' \
		| grep -o -m 1 "https.*/RSCode-.*-linux-$farch.tar.gz")
else
	TARBALL_LINK=$(wget --retry-connrefused --tries=30 -qO- \
		https://api.github.com/repos/rokartur/rscode/releases/latest \
		| sed 's/[()",{} ]/\n/g' \
		| grep -o -m 1 "https.*/RSCode-.*-linux-$farch.tar.gz")
fi

wget --retry-connrefused --tries=30 "$TARBALL_LINK" -O ./"${TARBALL_LINK##*/}"

mkdir -p ./AppDir/bin
tar -xzf ./"${TARBALL_LINK##*/}" -C ./AppDir/bin --strip-components=1
rm -f ./"${TARBALL_LINK##*/}"

# Metadata ships inside the archive
mv ./AppDir/bin/com.rokartur.rscode.desktop ./AppDir/
mv ./AppDir/bin/rscode.png ./AppDir/rscode.png
# The upstream 512x512 16-bit PNG is too large for the SquashFS metadata
# sidecar; downscale it so desktop integration and thumbnails still work
magick ./AppDir/rscode.png -resize 256x256 -depth 8 -strip ./AppDir/rscode.png

echo "$TARBALL_LINK" | awk -F'/' '{gsub(/^v/, "", $(NF-1)); print $(NF-1); exit}' > ~/version
