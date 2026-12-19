#!/bin/sh

set -eu

ARCH=$(uname -m)
export ARCH
export OUTPATH=./dist
export ADD_HOOKS="self-updater.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"

# Deploy dependencies
quick-sharun ./AppDir/bin/*

# Additional changes can be done in between here
# Fontconfig reads AppDir/etc/fonts/fonts.conf, which only lists host font
# directories. Add the fonts quick-sharun copied into AppDir/share/fonts.
sed -i '/^<fontconfig>$/a\	<dir prefix="relative">../../share/fonts</dir>' \
	./AppDir/etc/fonts/fonts.conf
echo 'FONTCONFIG_FILE=${SHARUN_DIR}/etc/fonts/fonts.conf' >> ./AppDir/.env

# Turn AppDir into AppImage
quick-sharun --make-appimage

# Full test under Xvfb needs llvmpipe, which debloated Mesa omits;
# use --simple-test for loader checks instead
quick-sharun --simple-test ./dist/*.AppImage
