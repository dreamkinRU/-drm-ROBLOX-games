import sys, urllib.request
try:
    urllib.request.urlopen("http://127.0.0.1:%s/ping" % sys.argv[1], timeout=1)
    sys.exit(0)
except Exception:
    sys.exit(1)
