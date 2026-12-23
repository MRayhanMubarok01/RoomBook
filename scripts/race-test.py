"""Uji 20 booking bersamaan untuk slot yang sama. Dijalankan dari dalam pod web.

Env: B (alamat API), U dan P (user dan password), DAY (tanggal YYYY-MM-DD).
"""
import collections
import http.cookiejar
import json
import os
import threading
import urllib.error
import urllib.request

B = os.environ.get("B", "http://roombook-web-svc")
jar = http.cookiejar.CookieJar()
opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(jar))


def call(method, path, data=None):
    req = urllib.request.Request(
        B + path, json.dumps(data).encode() if data else None,
        {"Content-Type": "application/json"}, method=method)
    try:
        with opener.open(req) as r:
            return r.status, json.load(r)
    except urllib.error.HTTPError as e:
        return e.code, json.load(e)


call("POST", "/api/login", {"username": os.environ["U"], "password": os.environ["P"]})
day = os.environ["DAY"]
body = {"equipment_id": 1, "start": day + "T10:00", "end": day + "T12:00", "purpose": "UJI-BERSAMAAN"}
results, lock = [], threading.Lock()


def attempt():
    code, data = call("POST", "/api/bookings", body)
    with lock:
        results.append((code, data))


threads = [threading.Thread(target=attempt) for _ in range(20)]
[t.start() for t in threads]
[t.join() for t in threads]

print("kode HTTP:", dict(collections.Counter(c for c, _ in results)))
print("pod yang melayani:", dict(collections.Counter(d["pod"] for _, d in results)))
for code, data in results:
    if code == 201:
        call("DELETE", "/api/bookings/%d" % data["booking"]["id"])
        print("booking uji dibatalkan, id", data["booking"]["id"])
