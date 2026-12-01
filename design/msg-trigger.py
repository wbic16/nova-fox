#!/usr/bin/env python3
"""Trigger / poll / read Jenkins jobs via REST as builders.
Usage: msg-trigger.py build <job> | status <job> | console <job> [n]"""
import re, subprocess, sys, urllib.request, urllib.error, base64, json

BASE = "http://100.88.154.1:8080"
creds = subprocess.run(["sudo", "-n", "cat", "/root/ldap-credentials.txt"],
                       capture_output=True, text=True).stdout
token = re.search(r"builders_api_token:\s*(\S+)", creds).group(1)
AUTH = "Basic " + base64.b64encode(f"builders:{token}".encode()).decode()

def req(method, path, data=None):
    r = urllib.request.Request(BASE + path, data=data, method=method)
    r.add_header("Authorization", AUTH)
    try:
        with urllib.request.urlopen(r, timeout=60) as resp:
            return resp.status, resp.read().decode("utf-8", "replace"), resp.headers
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode("utf-8", "replace"), e.headers

cmd, job = sys.argv[1], sys.argv[2]
if cmd == "build":
    st, body, _ = req("GET", "/crumbIssuer/api/json")
    d = json.loads(body)
    r = urllib.request.Request(BASE + f"/job/{job}/build", data=b"", method="POST")
    r.add_header("Authorization", AUTH)
    r.add_header(d["crumbRequestField"], d["crumb"])
    try:
        with urllib.request.urlopen(r, timeout=60) as resp:
            print("trigger:", resp.status, "queue:", resp.headers.get("Location"))
    except urllib.error.HTTPError as e:
        print("trigger:", e.code, e.read().decode()[:200])
elif cmd == "status":
    st, body, _ = req("GET", f"/job/{job}/lastBuild/api/json")
    d = json.loads(body)
    print(json.dumps({k: d.get(k) for k in ("number", "building", "result", "duration")}))
elif cmd == "console":
    n = sys.argv[3] if len(sys.argv) > 3 else "lastBuild"
    st, body, _ = req("GET", f"/job/{job}/{n}/consoleText")
    print(body)
