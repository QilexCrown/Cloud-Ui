"""Local-only Roblox UI test receiver. Stop with Ctrl+C after a test session."""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import json

ROOT = Path(__file__).resolve().parent.parent
FILES = {"/assets/keysystem-clouds.jpg": ROOT / "assets/keysystem-clouds.jpg", "/dist/main.lua": ROOT / "dist/main.lua", "/main.client.lua": ROOT / "main.client.lua",
         "/tests/V2Elements.lua": ROOT / "tests/V2Elements.lua"}


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        file = FILES.get(self.path)
        if file is None or not file.exists():
            self.send_error(404)
            return
        data = file.read_bytes()
        self.send_response(200)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_POST(self):
        if self.path != "/result":
            self.send_error(404)
            return
        length = min(int(self.headers.get("Content-Length", 0)), 65536)
        payload = json.loads(self.rfile.read(length))
        with (ROOT / ".v2-runtime-results.jsonl").open("a", encoding="utf-8") as output:
            output.write(json.dumps(payload) + "\n")
        print(json.dumps(payload), flush=True)
        self.send_response(200)
        self.end_headers()
        self.wfile.write(b"OK")

    def log_message(self, *_):
        pass


print("Cloud UI test receiver: 127.0.0.1:8643", flush=True)
ThreadingHTTPServer(("127.0.0.1", 8643), Handler).serve_forever()
