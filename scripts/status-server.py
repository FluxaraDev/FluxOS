#!/usr/bin/env python3
# Placeholder page on 8006 while the ISO builds: shows the autostart
# log live so the forwarded port never just 502s. Killed by autostart
# right before the real qemu viewer takes the port.
import html, pathlib
from http.server import BaseHTTPRequestHandler, HTTPServer

LOG = pathlib.Path("/tmp/fluxdev-autostart.log")

class H(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/log.txt":
            data = LOG.read_bytes() if LOG.exists() else b""
            self.send_response(200)
            self.send_header("Content-Type", "text/plain")
            self.send_header("Content-Disposition", "attachment; filename=fluxdev-build-log.txt")
            self.send_header("Content-Length", str(len(data)))
            self.end_headers()
            self.wfile.write(data)
            return
        tail = ""
        if LOG.exists():
            tail = "\n".join(LOG.read_text(errors="replace").splitlines()[-60:])
        body = f"""<!doctype html><meta charset=utf-8><meta http-equiv=refresh content=5>
<title>FluxDev OS building</title>
<body style="background:#1C0B26;color:#E0A8F8;font-family:monospace;padding:24px">
<h1 style="color:#FF4DFF">FluxDev OS is building...</h1>
<p>ISO build in progress. This page refreshes every 5s; when the VM
viewer takes over this port, you'll get the desktop instead.</p>
<p><a href="/log.txt" download style="color:#FF4DFF;border:1px solid #FF4DFF;padding:8px 16px;border-radius:8px;text-decoration:none">Save full log</a></p>
<pre style="white-space:pre-wrap">{html.escape(tail)}</pre></body>"""
        data = body.encode()
        self.send_response(200)
        self.send_header("Content-Type", "text/html")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)
    def log_message(self, *a):
        pass

HTTPServer(("0.0.0.0", 8006), H).serve_forever()
