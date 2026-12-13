#!/bin/sh
# Boot the built ISO in QEMU/KVM and serve the display over noVNC
# on port 6080 (forwarded by the Codespace — open it in your browser).
set -e
cd "$(dirname "$0")/.."
ISO=$(ls -t ./*.iso 2>/dev/null | head -1)
if [ -z "$ISO" ]; then
  echo "No ISO found. Run: bash scripts/build-iso.sh"
  exit 1
fi
echo "Booting $ISO"

KVM=""
if [ -e /dev/kvm ]; then
  KVM="-enable-kvm -cpu host"
  echo "KVM exposed — hardware acceleration ON"
else
  echo "No /dev/kvm — emulation fallback, expect slow"
fi

# noVNC bridge: browser -> websockify:6080 -> QEMU VNC:5900
websockify --web=/usr/share/novnc 6080 localhost:5900 &
echo "Open the forwarded port 6080 in your browser to see/control the VM"
echo "Screenshot anytime: bash scripts/screenshot.sh"

exec qemu-system-x86_64 \
  $KVM \
  -m 4096 -smp 4 \
  -cdrom "$ISO" -boot d \
  -vga virtio \
  -display vnc=:0 \
  -monitor unix:/tmp/fluxdev-monitor,server,nowait \
  -netdev user,id=net0 -device virtio-net-pci,netdev=net0 \
  -usb -device usb-tablet
