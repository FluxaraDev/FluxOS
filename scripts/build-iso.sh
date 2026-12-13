#!/bin/sh
# Build the FluxDev ISO with live-build. Run inside the Codespace
# (Debian container) or any Debian host. Needs root + several GB free.
set -e
cd "$(dirname "$0")/.."
bash scripts/unpack-assets.sh
df -h .
SUDO=""
[ "$(id -u)" -ne 0 ] && SUDO=sudo
# GitHub API pushes drop the exec bit; lb only runs auto/config if +x.
# Without it lb silently uses defaults (main-only) and firmware pkgs vanish.
chmod +x auto/config
$SUDO lb config
$SUDO lb build
ls -lh ./*.iso
sha256sum ./*.iso
echo "ISO built. Next: bash scripts/run-vm.sh"
