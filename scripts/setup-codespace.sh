#!/bin/sh
# Runs once when the Codespace is created.
set -e
SUDO=""
[ "$(id -u)" -ne 0 ] && SUDO=sudo
$SUDO apt-get update
$SUDO apt-get install -y \
  live-build ca-certificates \
  qemu-system-x86 qemu-utils ovmf \
  novnc websockify socat python3-pil \
  procps file
echo "== KVM check =="
ls -l /dev/kvm || echo "NO /dev/kvm — VM will fall back to slow emulation"
qemu-system-x86_64 --version
lb --version || true
echo "Setup done. Next: bash scripts/build-iso.sh"
