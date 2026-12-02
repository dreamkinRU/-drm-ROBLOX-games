#!/usr/bin/env python3
# serve.py — локальный loopback-сервер панели (только 127.0.0.1, порт DRM_PORT, по умолчанию 8377).
#   GET /            — панель studio.html (перегенерируется при смене build)
#   GET /ping        — {"ok":true,"build":...}
#   GET /update      — git fetch --prune + pull --ff-only (как tools\update.bat) → {"updated":bool,"old":...,"new":...}
#   GET /regen       — перегенерировать панель: sh tools/studio.sh studio.html
#   GET /<file>      — статика из корня репо (game-*.html и т.п.), без выхода за пределы корня
# Запуск: tools\start.bat поднимает автоматически; вручную: python tools\serve.py
import json, os, re, shutil, socket, subprocess, sys, threading, time
from urllib.parse import urlparse, parse_qs
SLUG_RE = re.compile(r'^g\d{2}-[a-z0-9-]+$')
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

ROOT = os.environ.get("DRM_ROOT") or os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PORT = int(os.environ.get("DRM_PORT", "8377"))
OUT = os.path.join(ROOT, "studio.html")
LAST = {"sha": None}
RBX_CACHE = {}
REMOTE = {"sha": None, "ts": 0}


def remote_sha():
    now = time.time()
    if REMOTE["sha"] and now - REMOTE["ts"] < 60:
        return REMOTE["sha"]
    r = None
    try:
        out = git("ls-remote", "origin", "main", timeout=15).stdout
        r = out.split()[0][:7] if out.strip() else None
    except Exception:
        pass
    REMOTE["sha"] = r
    REMOTE["ts"] = now
    return r
LOGF = os.path.join(ROOT, "logs", "serve.log")

def log(msg):
    line = "%s %s" % (time.strftime("%Y-%m-%d %H:%M:%S"), msg)
    print(line, flush=True)
    try:
        os.makedirs(os.path.dirname(LOGF), exist_ok=True)
        with open(LOGF, "a", encoding="utf-8") as f:
            f.write(line + "\n")
    except OSError:
        pass


def sh_cmd():
    cands = [os.environ.get("DRM_SH"), shutil.which("sh")]
    for base in (os.environ.get("ProgramFiles"), os.environ.get("ProgramFiles(x86)")):
        if base:
            cands.append(os.path.join(base, "Git", "bin", "sh.exe"))
            cands.append(os.path.join(base, "Git", "usr", "bin", "sh.exe"))
    la = os.environ.get("LOCALAPPDATA")
    if la:
        cands.append(os.path.join(la, "Programs", "Git", "bin", "sh.exe"))
    for c in cands:
        if c and os.path.isfile(c):
            return c
    return None


def git(*args, timeout=90):
    env = dict(os.environ)
    env["GIT_TERMINAL_PROMPT"] = "0"   # никогда не спрашивать логин/пароль — падать сразу
    env["GIT_OPTIONAL_LOCKS"] = "0"
    env["GIT_PAGER"] = "cat"           # без less — иначе git pull зависнет в окне cmd
    env["PAGER"] = "cat"
    env["GCM_INTERACTIVE"] = "never"   # Git Credential Manager без GUI-промпта (главная причина виса на Windows)
    env["GIT_CONFIG_COUNT"] = "1"      # credential.helper= (пустой) — никаких credential-helper'ов вообще
    env["GIT_CONFIG_KEY_0"] = "credential.helper"
    env["GIT_CONFIG_VALUE_0"] = ""
    try:
        return subprocess.run(["git", "-C", ROOT] + list(args), capture_output=True, text=True, timeout=timeout, env=env)
    except subprocess.TimeoutExpired:
        class _R:
            returncode = -1
            stdout = ""
            stderr = "TIMEOUT %ss: git %s" % (timeout, " ".join(args))
        return _R()


def sha():
    try:
        return git("rev-parse", "--short", "HEAD").stdout.strip() or "local"
    except Exception:
        return "local"


def gen():
    sh = sh_cmd()
    if not sh:
        return False
    env = dict(os.environ)
    env["DRM_ROOT"] = ROOT
    try:
        r = subprocess.run([sh, os.path.join("tools", "studio.sh"), "studio.html"],
                           cwd=ROOT, capture_output=True, text=True, env=env, timeout=240)
        LAST["sha"] = sha()
        return r.returncode == 0
    except Exception:
        return False


def run_tool(args, timeout):
    sh = sh_cmd()
    if not sh:
        return {"ok": False, "error": "нет sh (Git for Windows)", "out": ""}
    env = dict(os.environ)
    env["DRM_ROOT"] = ROOT
    try:
        r = subprocess.run([sh, os.path.join("tools", args[0])] + args[1:],
                           cwd=ROOT, capture_output=True, text=True, env=env, timeout=timeout)
        out = (r.stdout + r.stderr).strip()
        return {"ok": r.returncode == 0, "out": out[-1500:]}
    except Exception as e:
        return {"ok": False, "error": str(e), "out": ""}


UPDATE_LOCK = threading.Lock()


def do_update():
    # один /update за раз: кнопка + автопроверка каждые 120с не должны пересекаться (index.lock)
    if not UPDATE_LOCK.acquire(blocking=False):
        return {"ok": True, "busy": True, "old": sha(), "new": sha(),
                "log": "уже выполняется другое обновление — подожди"}
    try:
        return _do_update_inner()
    finally:
        UPDATE_LOCK.release()


def _do_update_inner():
    old = sha()
    log = []
    try:
        r1 = git("fetch", "--prune", "origin", "+refs/heads/*:refs/remotes/origin/*", timeout=120)
        log.append((r1.stderr or r1.stdout or "").strip()[-500:])
        br = git("branch", "--show-current", timeout=30).stdout.strip()
        clean = git("status", "--porcelain", timeout=30).stdout.strip() == ""
        if br and br != "main":
            if clean:
                git("checkout", "main", timeout=30)
                log.append("ветка %s -> main" % br)
            else:
                log.append("ветка %s и грязное дерево — checkout main пропущен" % br)
        r2 = git("pull", "--ff-only", timeout=120)
        if r2.returncode != 0:
            log.append((r2.stderr or r2.stdout or "").strip()[-300:])
            clean = git("status", "--porcelain", timeout=30).stdout.strip() == ""
            if clean:
                git("reset", "--hard", "origin/main", timeout=60)
                log.append("pull не ff -> reset --hard origin/main (чистое дерево, только получение, push никогда)")
            else:
                log.append("pull не прошёл и дерево грязное — без ручных действий не трогаю")
        else:
            log.append((r2.stderr or r2.stdout or "").strip()[-500:])
    except Exception as e:
        log.append("error: %s" % e)
    new = sha()
    LAST["sha"] = None
    return {"ok": True, "updated": new != old, "old": old, "new": new,
            "log": "\n".join(x for x in log if x)}


CT = {".html": "text/html; charset=utf-8", ".js": "text/javascript; charset=utf-8",
      ".css": "text/css; charset=utf-8", ".json": "application/json; charset=utf-8",
      ".png": "image/png", ".svg": "image/svg+xml", ".md": "text/markdown; charset=utf-8"}


class H(BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def _json(self, obj, code=200):
        b = json.dumps(obj, ensure_ascii=False).encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Cache-Control", "no-store")
        self.send_header("Content-Length", str(len(b)))
        self.end_headers()
        self.wfile.write(b)

    def _file(self, f):
        if not os.path.isfile(f):
            self._json({"ok": False, "error": "not found"}, 404)
            return
        b = open(f, "rb").read()
        self.send_response(200)
        self.send_header("Cache-Control", "no-store")
        self.send_header("Content-Type", CT.get(os.path.splitext(f)[1].lower(), "application/octet-stream"))
        self.send_header("Content-Length", str(len(b)))
        self.end_headers()
        self.wfile.write(b)

    def do_GET(self):
        p = self.path.split("?")[0]
        if p == "/ping":
            self._json({"ok": True, "build": sha(), "root": ROOT, "rbx": True, "remote": remote_sha()})
        elif p == "/update":
            try:
                r = do_update()
                log("/update -> " + json.dumps(r, ensure_ascii=False)[:400])
                self._json(r)
            except Exception as e:
                log("/update ERROR " + str(e))
                self._json({"ok": False, "error": str(e)}, 500)
        elif p == "/regen":
            ok = gen()
            log("/regen ok=%s build=%s" % (ok, sha()))
            self._json({"ok": ok, "build": sha()})
        elif p == "/publish":
            q = parse_qs(urlparse(self.path).query)
            g = q.get("g", [""])[0]
            op = q.get("op", [""])[0]
            if not SLUG_RE.match(g) or op not in ("publish", "unpublish", "ver"):
                self._json({"ok": False, "error": "bad params"}, 400)
                return
            if not os.environ.get("ROBLOX_CLOUD_KEY"):
                log("/publish %s %s -> нет ROBLOX_CLOUD_KEY" % (op, g))
                self._json({"ok": False, "game": g, "op": op,
                            "error": "нет ROBLOX_CLOUD_KEY в env сервера — задай в окне перед запуском serve.bat, либо tools\setenv-universe.bat + set ROBLOX_CLOUD_KEY",
                            "out": ""})
                return
            r = run_tool(["opencloud.sh", op, g], 60)
            r.update({"ok": r["ok"], "game": g, "op": op})
            log("/publish %s %s -> ok=%s %s" % (op, g, r["ok"], r.get("out", "")[-200:]))
            self._json(r)
        elif p == "/rbx":
            q = parse_qs(urlparse(self.path).query)
            h = q.get("h", [""])[0]
            u = q.get("u", [""])[0]
            hosts = {"explore": "https://apis.roblox.com/explore-api/",
                     "games": "https://games.roblox.com/"}
            allowed = ("v1/get-sorts", "v1/get-sort-content", "v1/games", "v1/games/votes")
            if h not in hosts or ".." in u or not any(u == a or u.startswith(a + "?") for a in allowed):
                self._json({"ok": False, "error": "bad rbx params"}, 400)
                return
            url = hosts[h] + u
            now = time.time()
            c = RBX_CACHE.get(url)
            if c and now - c[0] < 300:
                self._json(c[1])
                return
            try:
                import urllib.request, ssl
                ua = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0 Safari/537.36"
                def _fetch(ctx):
                    req = urllib.request.Request(url, headers={"User-Agent": ua, "Accept": "application/json", "Accept-Language": "en-US,en;q=0.9"})
                    return urllib.request.urlopen(req, timeout=25, context=ctx)
                ctxs = []
                try:
                    import certifi
                    ctxs.append(ssl.create_default_context(cafile=certifi.where()))
                except Exception:
                    pass
                ctxs.append(ssl.create_default_context())
                ctxs.append(ssl._create_unverified_context())
                r = None
                for i, ctx in enumerate(ctxs):
                    try:
                        r = _fetch(ctx)
                        break
                    except Exception as e:
                        log("/rbx %s ctx#%d fail: %s" % (u[:60], i, e))
                if r is None:
                    raise RuntimeError("all TLS contexts failed (last: %s)" % e)
                with r:
                    data = json.loads(r.read().decode("utf-8", "replace"))
                RBX_CACHE[url] = (now, data)
                log("/rbx %s ok" % u[:90])
                self._json(data)
            except Exception as e:
                log("/rbx %s ERROR %s" % (u[:90], e))
                self._json({"ok": False, "error": str(e)}, 502)
        elif p == "/qa":
            r = run_tool(["qa-all.sh"], 180)
            log("/qa -> ok=%s %s" % (r["ok"], r.get("out", "")[-200:]))
            self._json(r)
        elif p in ("/", "", "/studio.html"):
            if LAST["sha"] != sha():
                gen()
            self._file(OUT)
        else:
            f = os.path.normpath(os.path.join(ROOT, p.lstrip("/")))
            if f.startswith(ROOT) and os.path.isfile(f):
                self._file(f)
            else:
                self._json({"ok": False, "error": "not found"}, 404)


def main():
    s = socket.socket()
    s.settimeout(1)
    try:
        s.connect(("127.0.0.1", PORT))
        busy = True
    except OSError:
        busy = False
    finally:
        s.close()
    if busy:
        try:
            import urllib.request
            urllib.request.urlopen("http://127.0.0.1:%d/ping" % PORT, timeout=2)
            log("serve.py: уже запущен — http://127.0.0.1:%d/" % PORT)
            return
        except Exception:
            log("порт %d занят чужим процессом — выход" % PORT)
            sys.exit(1)
    if os.environ.get("DRM_SKIP_GEN") != "1":
        gen()
    LAST["sha"] = sha()
    srv = ThreadingHTTPServer(("127.0.0.1", PORT), H)
    try:
        with open(os.path.join(ROOT, ".drm-serve.pid"), "w") as f:
            f.write(str(os.getpid()))
    except OSError:
        pass
    log("drmRobloxStudio panel: http://127.0.0.1:%d/  build=%s" % (PORT, sha()))
    log("root=%s  log=%s  pid=.drm-serve.pid" % (ROOT, LOGF))
    srv.serve_forever()


if __name__ == "__main__":
    try:
        main()
    except Exception:
        import traceback
        log("CRASH:\n" + traceback.format_exc())
        sys.exit(1)
