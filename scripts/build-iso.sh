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
# Stale generated config blocks new defaults (man lb_config): remove
# generated files only, keep our package-lists/includes.chroot.
$SUDO rm -f config/binary config/bootstrap config/chroot config/common config/source
$SUDO lb config
grep -E "LB_ARCHIVE_AREAS|LB_PARENT_ARCHIVE_AREAS|LB_DISTRIBUTION=" config/common config/bootstrap 2>/dev/null || true
$SUDO lb build
ls -lh ./*.iso
sha256sum ./*.iso
echo "ISO built. Next: bash scripts/run-vm.sh"
