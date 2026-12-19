#!/bin/sh
# Build the repacked RSCode AppImage in a fresh pkgforge Arch Linux container.
set -eu

IMAGE=ghcr.io/pkgforge-dev/archlinux:latest
SRC=$PWD
mkdir -p "$SRC/dist"
REPO=${GITHUB_REPOSITORY:-$(git remote get-url origin 2>/dev/null \
	| sed -e 's|https://github.com/||' -e 's|git@github.com:||' -e 's|\.git$||')}
REPO=${REPO:-psadi/rscode-appimage}

docker run --rm \
	-v "$SRC":/src:ro \
	-v "$SRC/dist":/out \
	-w /work \
	-e CI=1 \
	-e GITHUB_REPOSITORY="$REPO" \
	-e HOST_UID="$(id -u)" \
	-e HOST_GID="$(id -g)" \
	"$IMAGE" sh -c '
		set -eu
		mkdir -p /work
		cp /src/get-dependencies.sh /src/make-appimage.sh /src/setup-builder.sh /work/
		cd /work
		sh /src/setup-builder.sh
		sh ./get-dependencies.sh
		sh ./make-appimage.sh
		cp -a dist/. /out/
		chown -R "$HOST_UID:$HOST_GID" /out
	'
