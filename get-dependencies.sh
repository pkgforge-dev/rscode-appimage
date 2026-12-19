#!/bin/sh

set -eu

ARCH=$(uname -m)

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
# No compilation needed: RSCode is a prebuilt release tarball.
# webkit2gtk-4.1/gtk3 provide the libraries rscode links to and dlopens.
# hyphen-en provides the dictionaries WebKit expects at build time.
# imagemagick downsizes the upstream icon for the SquashFS sidecar.
# ttf-dejavu gives rscode a fallback sans font even on fontless systems.
pacman -Syu --needed --noconfirm \
	webkit2gtk-4.1 \
	gtk3 \
	hyphen-en \
	imagemagick \
	ttf-dejavu

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano

# Comment this out if you need an AUR package
#make-aur-package PACKAGENAME

# No manual build steps: the upstream release archive is downloaded
# directly by make-appimage.sh.
