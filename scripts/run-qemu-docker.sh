#!/bin/sh
# Boot the built FluxDev ISO via qemus/qemu (QEMU in Docker).
# Works in a Codespace (KVM exposed, docker available) or any Linux
# host with Docker + /dev/kvm. Web viewer: port 8006.
set -e
cd "$(dirname "$0")/.."

ISO=$(ls -t ./*.iso 2>/dev/null | head -1)
if [ -z "$ISO" ]; then
  echo "No ISO found. Run: bash scripts/build-iso.sh"
  exit 1
fi
# docker-compose.yml binds this exact name as /boot.iso
cp -f "$ISO" ./fluxdev-debian-amd64.iso
echo "Booting $ISO via qemux/qemu — open forwarded port 8006 in your browser"

if docker compose version >/dev/null 2>&1; then
  exec docker compose up
else
  exec docker run --rm -it --name fluxdev-qemu \
    -e RAM_SIZE=4G -e CPU_CORES=4 -e DISK_SIZE=32G \
    --device=/dev/kvm --device=/dev/net/tun \
    --cap-add NET_ADMIN \
    -p 8006:8006 \
    -v "$PWD/qemu-storage:/storage" \
    -v "$PWD/fluxdev-debian-amd64.iso:/boot.iso" \
    --stop-timeout 120 \
    qemux/qemu
fi
