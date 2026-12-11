"""Serves build/web locally at http://127.0.0.1:8080 with SPA fallback: any
path that isn't a file (/product/p51, /compare?ids=..., /outfit) gets
index.html, so links and refreshes work like on a real host.

For local testing only; see README.md for what a production host needs.

Run: flutter build web --release && python3 tool/serve_web.py [port] [folder]
"""
import http.server
import os
import sys

PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 8080
ROOT = (sys.argv[2] if len(sys.argv) > 2 else
        os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "build", "web"))


class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=ROOT, **kwargs)

    def send_head(self):
        path = self.translate_path(self.path)
        if not os.path.exists(path) or (os.path.isdir(path) and self.path.rstrip("/").split("?")[0]):
            self.path = "/index.html"
        return super().send_head()


print(f"Serving {os.path.normpath(ROOT)} at http://127.0.0.1:{PORT}")
http.server.ThreadingHTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
