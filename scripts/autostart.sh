#!/bin/sh
# Codespace autostart: status page on 8006 immediately, unpack assets,
# build the ISO if needed, then swap the status page for the
# qemus/qemu viewer. Log at /tmp/fluxdev-autostart.log
cd "$(dirname "$0")/.."
exec >>/tmp/fluxdev-autostart.log 2>&1
echo "== FluxDev autostart $(date) =="

# Status page first so port 8006 answers instead of 502 during build.
pkill -f "[s]tatus-server.py" 2>/dev/null || true
nohup python3 scripts/status-server.py >/tmp/fluxdev-status.log 2>&1 &
echo $! > /tmp/fluxdev-status.pid
echo "Status page up on 8006 (build log, auto-refresh)."

bash scripts/unpack-assets.sh

if ! ls ./*.iso >/dev/null 2>&1; then
  echo "No ISO yet — building (first boot takes a while)…"
  bash scripts/build-iso.sh || { echo "BUILD FAILED — see log above"; exit 1; }
fi

echo "ISO ready. Starting qemus/qemu viewer on port 8006…"
kill "$(cat /tmp/fluxdev-status.pid)" 2>/dev/null || true
sleep 1
nohup bash scripts/run-qemu-docker.sh >/tmp/fluxdev-qemu.log 2>&1 &
echo "VM starting. Open forwarded port 8006 in your browser."
echo "Fallback viewer (no Docker): bash scripts/run-vm.sh  -> port 6080"
