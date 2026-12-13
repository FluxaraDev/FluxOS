#!/bin/sh
# Binary assets (cursor pack, animated WebP wallpaper, logo, sounds)
# ship in the repo as base64 chunks because the push path is text-only.
# This reassembles and extracts them into the live-build tree.
set -e
cd "$(dirname "$0")/.."
if [ -f config/includes.chroot/usr/share/wallpapers/fluxdev/fluxdev-wallpaper-animated.webp ] \
   && [ -f config/includes.chroot/usr/share/icons/FluxDev/cursors/default ]; then
  echo "Assets already unpacked"
  exit 0
fi
cat assets/part-*.b64 | base64 -d > /tmp/fluxdev-assets.tar.xz
echo "540e87d1183727aafa6bb0733ffae211c3ccf63c72947b8366993fe952de3a03  /tmp/fluxdev-assets.tar.xz" | sha256sum -c -
mkdir -p config/includes.chroot
tar -xJf /tmp/fluxdev-assets.tar.xz -C config/includes.chroot
echo "Assets unpacked: cursor pack, wallpaper, logo, sounds"
