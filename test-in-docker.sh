#!/bin/sh
# Smoke-test the built AppImage in a clean pkgforge Arch Linux container
# with only Sway installed (no WebKitGTK, GTK3, DejaVu or app deps).
set -eu

IMAGE=ghcr.io/pkgforge-dev/archlinux:latest
mkdir -p "$PWD/dist"

# Use a real render node when available so the bundled Mesa drivers work.
set --
if [ -d /dev/dri ]; then
	set -- --device /dev/dri:/dev/dri
fi

docker run --rm -i "$@" \
	-v "$PWD/dist":/dist:ro \
	-w /tmp \
	--entrypoint sh \
	"$IMAGE" -s <<'EOT'
set -eu
pacman -Sy --needed --noconfirm sway >/dev/null
echo "App-related packages installed (expect none beyond sway deps):"
pacman -Q | grep -E "^(webkit2gtk|gtk3|ttf-|noto|gnu-free)" || echo "  none"

APP=$(ls -1 /dist/*.AppImage | head -n 1)
echo "Testing $APP"
cp "$APP" /tmp/app.AppImage
chmod +x /tmp/app.AppImage
export APPIMAGE_EXTRACT_AND_RUN=1
echo "CLI version check:"
/tmp/app.AppImage --version

cp /usr/bin/sway /tmp/sway
chmod +x /tmp/sway
export XDG_RUNTIME_DIR=/tmp/xdg
mkdir -p "$XDG_RUNTIME_DIR"
chmod 700 "$XDG_RUNTIME_DIR"
printf 'output * bg #000000 solid_color\n' >/tmp/sway.conf
export WLR_BACKENDS=headless WLR_RENDERER=gles2 WLR_HEADLESS_OUTPUTS=1

dbus-run-session -- sh -c '
/tmp/sway --unsupported-gpu -c /tmp/sway.conf >/tmp/sway.log 2>&1 &
spid=$!
sleep 3
export WAYLAND_DISPLAY=wayland-1 APPIMAGE_EXTRACT_AND_RUN=1
/tmp/app.AppImage --no-sandbox --user-data-dir=/tmp/rscode-clean >/tmp/app.log 2>&1 &
apid=$!
sleep 8
if kill -0 $apid 2>/dev/null; then
	echo "PASS: AppImage stayed alive for 8 seconds"
	kill $apid 2>/dev/null || :
	kill $spid 2>/dev/null || :
	exit 0
else
	cat /tmp/app.log
	echo "FAIL: AppImage exited early" >&2
	kill $spid 2>/dev/null || :
	exit 1
fi
'
EOT
