#!/bin/sh
# Build the FluxDev ISO with live-build. Run inside the Codespace
# (Debian container) or any Debian host. Needs root + several GB free.
set -e
cd "$(dirname "$0")/.."
bash scripts/unpack-assets.sh
df -h .
SUDO=""
[ "$(id -u)" -ne 0 ] && SUDO=sudo
$SUDO lb config
$SUDO lb build
ls -lh ./*.iso
sha256sum ./*.iso
echo "ISO built. Next: bash scripts/run-vm.sh"
