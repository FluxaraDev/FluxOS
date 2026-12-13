#!/bin/sh
# Codespace autostart: unpack assets, build the ISO if needed, then
# boot it in qemus/qemu (web viewer / Guacamole-style remote desktop
# on forwarded port 8006). Runs detached; log at /tmp/fluxdev-autostart.log
cd "$(dirname "$0")/.."
exec >>/tmp/fluxdev-autostart.log 2>&1
echo "== FluxDev autostart $(date) =="

bash scripts/unpack-assets.sh

if ! ls ./*.iso >/dev/null 2>&1; then
  echo "No ISO yet — building (first boot takes a while)…"
  bash scripts/build-iso.sh || { echo "BUILD FAILED — see log above"; exit 1; }
fi

echo "Starting qemus/qemu viewer on port 8006…"
# Detached so the Codespace terminal stays free; viewer auto-forwards.
nohup bash scripts/run-qemu-docker.sh >/tmp/fluxdev-qemu.log 2>&1 &
echo "VM starting. Open forwarded port 8006 in your browser."
echo "Fallback viewer (no Docker): bash scripts/run-vm.sh  -> port 6080"
