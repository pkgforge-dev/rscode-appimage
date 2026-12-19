# RSCode AppImage

[![Build Status](https://github.com/psadi/rscode-appimage/actions/workflows/appimage.yml/badge.svg)](https://github.com/psadi/rscode-appimage/actions/workflows/appimage.yml)
[![Latest Release](https://img.shields.io/github/v/release/psadi/rscode-appimage?sort=semver&display_name=release&label=release)](https://github.com/psadi/rscode-appimage/releases/latest)

Unofficial portable Linux AppImage for
[RSCode](https://github.com/rokartur/rscode), repacked from the upstream
prebuilt release archive using
[pkgforge-dev/TEMPLATE-AppImage](https://github.com/pkgforge-dev/TEMPLATE-AppImage)
(`quick-sharun`, `sharun`, uruntime + DwarFS).

No compilation is done: the upstream Linux tarball is unpacked and its desktop
entry and icon are reused. Graphics libraries come from pkgforge's debloated
Mesa/Vulkan packages.

## Download

Grab the latest AppImage (and optional `.zsync` delta metadata) from
[Releases](https://github.com/psadi/rscode-appimage/releases/latest):

- `RSCode-<version>-anylinux-x86_64.AppImage`
- `RSCode-<version>-anylinux-aarch64.AppImage`
- `RSCode-<version>-anylinux-<arch>.AppImage.zsync`

```sh
chmod +x RSCode-*-anylinux-x86_64.AppImage
./RSCode-*-anylinux-x86_64.AppImage
```

## Features

- Works without FUSE via pkgforge `uruntime`, with extract-and-run fallback.
- Bundles glibc/`ld-linux`, WebKitGTK 4.1, GTK3, GStreamer libraries,
  `libxkbcommon`, fontconfig, DejaVu fonts, CA certificates, hyphen
  dictionaries and other runtime dependencies.
- Bundles debloated Mesa/Vulkan (`get-debloated-pkgs --add-common --prefer-nano`)
  so it does not depend on the host Mesa version. A GPU/render node is required;
  debloated Mesa omits LLVM `llvmpipe`.
- Includes zsync update metadata and pkgforge's `self-updater.hook`, so
  AppImageUpdate-compatible tools can update in place.
- Uses debloated `webkit2gtk-4.1-mini` and Mesa/Vulkan packages.
- Archived at ~204.6 MiB, smaller than the official ~217 MiB AppImage.

## Automated upstream tracking

`.github/workflows/appimage.yml` keeps the package up to date:

- Runs on every push to `main`, every 6 hours on a schedule, and manually via
  `workflow_dispatch` (optionally with a specific upstream `version`).
- Resolves the latest stable [upstream RSCode release](https://github.com/rokartur/rscode/releases)
  from the GitHub API.
- On scheduled runs, skips the build when `LATEST_VERSION` already matches the
  latest upstream version.
- Builds `x86_64` and `aarch64` AppImages inside
  `ghcr.io/pkgforge-dev/archlinux:latest` and tests them.
- Publishes a new GitHub release and updates `LATEST_VERSION` via
  `pkgforge-dev/make-stable-appimage-release`.

## Local build and test

Build in a fresh pkgforge Arch Linux container:

```sh
./build-in-docker.sh
```

Smoke-test the resulting AppImage in a clean Arch container with only Sway
installed (headless Wayland + `/dev/dri`):

```sh
./test-in-docker.sh
```

Host check:

```sh
./dist/RSCode-*-anylinux-x86_64.AppImage --version
timeout 10s ./dist/RSCode-*-anylinux-x86_64.AppImage \
  --no-sandbox --user-data-dir=/tmp/rscode-data
```

## Files

- `get-dependencies.sh` — installs Arch build dependencies and debloated
  packages (`webkit2gtk-4.1-mini`, Mesa/Vulkan, GTK3, ICU, etc.), downloads
  and extracts the upstream RSCode tarball, and writes `~/version`.
- `make-appimage.sh` — template-style script: deploys dependencies with
  `quick-sharun`, fixes bundled fontconfig discovery, builds the AppImage with
  update info and runs `quick-sharun --simple-test`.
- `build-in-docker.sh` — local Docker build helper matching CI.
- `test-in-docker.sh` — clean-container smoke test.
- `.github/workflows/appimage.yml` — build, upstream check, release workflow.

## Credits

- [RSCode](https://github.com/rokartur/rscode) by rokartur
- [pkgforge-dev/TEMPLATE-AppImage](https://github.com/pkgforge-dev/TEMPLATE-AppImage)
  and [Anylinux-AppImages](https://github.com/pkgforge-dev/Anylinux-AppImages)
