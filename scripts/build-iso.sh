#!/bin/sh
# Build the FluxDev ISO with live-build. Run inside the Codespace
# (Debian container) or any Debian host. Needs root + several GB free.
set -e
cd "$(dirname "$0")/.."
# Stamp the log with the exact code being built, so a stale Codespace
# checkout (fix not pulled) is visible in the log itself, not guessed at.
echo "FluxDev build-iso.sh HEAD: $(git rev-parse --short HEAD 2>/dev/null || echo unknown)"
bash scripts/unpack-assets.sh
df -h .
SUDO=""
[ "$(id -u)" -ne 0 ] && SUDO=sudo
# GitHub API pushes drop the exec bit; lb only runs auto/config if +x.
# Without it lb silently uses defaults (main-only) and firmware pkgs vanish.
chmod +x auto/config config/hooks/live/*.binary config/includes.chroot/lib/live/config/9999-fluxdev-theme config/includes.chroot/usr/local/bin/fluxdev-apply-theme 2>/dev/null || true
python3 scripts/make-grub-splash.py || echo "splash generation skipped"
# Stale generated config blocks new defaults (man lb_config): remove
# generated files only, keep our package-lists/includes.chroot.
$SUDO rm -f config/binary config/bootstrap config/chroot config/common config/source
$SUDO lb config
grep -E "LB_ARCHIVE_AREAS|LB_PARENT_ARCHIVE_AREAS|LB_DISTRIBUTION=" config/common config/bootstrap 2>/dev/null || true
# sse3-support preinst runs an SSE3 test binary that fails inside the
# Codespace container chroot (hard dep of Qt WebEngine/KDE). Override
# via its documented IGNORE_ISA env, plus a local stub package v999
# with no test, whichever path live-build takes.
export IGNORE_ISA=1
mkdir -p config/packages.chroot /tmp/sse3-stub/DEBIAN
cat > /tmp/sse3-stub/DEBIAN/control <<'CTL'
Package: sse3-support
Version: 999
Architecture: amd64
Multi-Arch: foreign
Maintainer: FluxDev <fluxdev@localhost>
Description: Dummy sse3-support override for container builds
 Real SSE3 check fails in the build chroot; target hardware has SSE3.
CTL
# Fail loud, never silent: a skipped stub means apt installs the real
# sse3-support 27, its preinst SSE3 test dies in the chroot, and the
# whole build fails an hour in with the error scrolled off the tail.
# config/apt/preferences pins sse3-support to version 999 (priority
# 1001) so apt must take this stub over the archive package.
chmod 755 /tmp/sse3-stub /tmp/sse3-stub/DEBIAN
dpkg-deb --build /tmp/sse3-stub config/packages.chroot/sse3-support_999_amd64.deb
echo "sse3 stub: $(dpkg-deb -f config/packages.chroot/sse3-support_999_amd64.deb Package Version Architecture | tr '\n' ' ')"
grep -A2 "Package: sse3-support" config/apt/preferences
$SUDO env IGNORE_ISA=1 lb build
ls -lh ./*.iso
sha256sum ./*.iso
echo "ISO built. Next: bash scripts/run-vm.sh"
