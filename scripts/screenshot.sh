#!/bin/sh
# Grab a PNG screenshot of the running VM via the QEMU monitor.
set -e
OUT="${1:-fluxdev-vm.png}"
echo "screendump /tmp/fluxdev-vm.ppm" | socat - UNIX-CONNECT:/tmp/fluxdev-monitor
sleep 1
python3 -c "from PIL import Image; Image.open('/tmp/fluxdev-vm.ppm').save('$OUT')"
ls -lh "$OUT"
echo "Saved $OUT"
