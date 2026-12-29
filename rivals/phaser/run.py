"""The horde in Phaser, in Chrome without a window but on the graphics card: run.py FOES STEPS [IMAGE.png]"""
import base64, http.server, pathlib, shutil, subprocess, sys, tempfile, threading
here, a, done = pathlib.Path(__file__).parent, sys.argv[1:], threading.Event()
class Page(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *x): super().__init__(*x, directory=str(here))
    def log_message(self, *x): pass
    def do_POST(self):
        line, _, image = self.rfile.read(int(self.headers["Content-Length"])).decode().partition("\n")
        print(line, file=sys.stderr, flush=True)
        if image and len(a) > 2: pathlib.Path(a[2]).write_bytes(base64.b64decode(image.split(",")[1]))
        self.send_response(204); self.end_headers(); done.set()
web = http.server.ThreadingHTTPServer(("127.0.0.1", 0), Page)
threading.Thread(target=web.serve_forever, daemon=True).start()
chrome = next(p for p in ("C:/Program Files/Google/Chrome/Application/chrome.exe", "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe") if pathlib.Path(p).is_file())
home = tempfile.mkdtemp()
p = subprocess.Popen([chrome, "--headless=new", f"--user-data-dir={home}", "--no-first-run", "--window-size=1280,900", "--force-device-scale-factor=1", "--disable-gpu-vsync", "--disable-frame-rate-limit", "--use-angle=d3d11", "--ignore-gpu-blocklist",
    f"http://127.0.0.1:{web.server_port}/index.html?foes={a[0]}&steps={a[1]}" + ("&shot=1" if len(a) > 2 else "")], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
ok = done.wait(400)
subprocess.run(["taskkill", "/PID", str(p.pid), "/T", "/F"], capture_output=True)
shutil.rmtree(home, ignore_errors=True)
sys.exit(0 if ok else 1)
