"""Serves the admin preview on this computer only: http://localhost:5055

NOTE: a release build of the preview stops on the loading screen: the fake
database (fake_cloud_firestore) only passes Firebase's platform check in
debug mode. Run it in debug mode instead:

    flutter run -d web-server --web-port 5055 --web-hostname 127.0.0.1 -t tool/admin_preview.dart

then open http://127.0.0.1:5055/admin and press "Skip sign-in".

Old way (release build, currently broken):

    flutter build web -t tool/admin_preview.dart -o build/admin_preview
    python3 tool/serve_admin_preview.py

Every unknown path (like /admin/products) gets index.html, so reloads work.
"""
import http.server
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'build', 'admin_preview')


class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *a, **kw):
        super().__init__(*a, directory=ROOT, **kw)

    def send_head(self):
        path = self.translate_path(self.path)
        if not os.path.exists(path):
            self.path = '/index.html'
        return super().send_head()


if __name__ == '__main__':
    print('Admin preview: http://localhost:5055/admin')
    http.server.ThreadingHTTPServer(('127.0.0.1', 5055), Handler).serve_forever()
