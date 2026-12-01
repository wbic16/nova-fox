#!/usr/bin/env python3
"""Create the demo43 Jenkins jobs by cloning the demo35 configs
(REST as the builders identity; token read in-process from the
root-only credentials file, never printed)."""
import re, subprocess, sys, urllib.request, urllib.error, base64, json

BASE = "http://100.88.154.1:8080"

creds = subprocess.run(["sudo", "-n", "cat", "/root/ldap-credentials.txt"],
                       capture_output=True, text=True).stdout
token = re.search(r"builders_api_token:\s*(\S+)", creds).group(1)
AUTH = "Basic " + base64.b64encode(f"builders:{token}".encode()).decode()

def req(method, path, data=None, ctype=None):
    r = urllib.request.Request(BASE + path, data=data, method=method)
    r.add_header("Authorization", AUTH)
    if ctype:
        r.add_header("Content-Type", ctype)
    try:
        with urllib.request.urlopen(r, timeout=60) as resp:
            return resp.status, resp.read().decode("utf-8", "replace")
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode("utf-8", "replace")

def crumb():
    st, body = req("GET", "/crumbIssuer/api/json")
    d = json.loads(body)
    return {d["crumbRequestField"]: d["crumb"]}

def get_config(job):
    st, body = req("GET", f"/job/{job}/config.xml")
    assert st == 200, (job, st)
    return body

CRUMB = crumb()

def create(name, xml):
    r = urllib.request.Request(BASE + f"/createItem?name={name}",
                               data=xml.encode(), method="POST")
    r.add_header("Authorization", AUTH)
    r.add_header("Content-Type", "text/xml")
    for k, v in CRUMB.items():
        r.add_header(k, v)
    try:
        with urllib.request.urlopen(r, timeout=60) as resp:
            st, body = resp.status, resp.read().decode("utf-8", "replace")
    except urllib.error.HTTPError as e:
        st, body = e.code, e.read().decode("utf-8", "replace")
    print(name, "create:", st, body[:120].replace("\n", " "))
    return st

AREA = "/home/wbic16/nf-env/areas/demo43/engine/integration"

# ---- probe job -------------------------------------------------------------
cfg = get_config("nova-fox-e2e-demo35-probe")
shell = f"""cd {AREA}
CHROME_BIN=$(find /home/wbic16/.cache/ms-playwright -path '*chrome-linux64/chrome' -type f | sort | tail -1)
NF_TOKEN_FILE=/home/wbic16/msg-probe/token.txt NF_CHROME="$CHROME_BIN" NF_PORT=9418 timeout 1500 node probe-msg.mjs"""
cfg = re.sub(r"<description>.*?</description>",
             "<description>Nova Fox P-1 (mutable subspace geometry) dedicated probe: two fresh contexts against the REAL gateway — A carves a trench in ashfall through the real write path, B renders it from the scroll alone; spawn/sealing refusals by name.</description>",
             cfg, flags=re.S)
cfg = re.sub(r"<command>.*?</command>",
             lambda m: "<command>" + shell.replace("&", "&amp;") + "</command>",
             cfg, flags=re.S)
def delete(name):
    r = urllib.request.Request(BASE + f"/job/{name}/doDelete",
                               data=b"", method="POST")
    r.add_header("Authorization", AUTH)
    for k, v in CRUMB.items():
        r.add_header(k, v)
    try:
        with urllib.request.urlopen(r, timeout=60) as resp:
            print(name, "delete:", resp.status)
    except urllib.error.HTTPError as e:
        print(name, "delete:", e.code)

delete("nova-fox-e2e-demo43-probe")
st = create("nova-fox-e2e-demo43-probe", cfg)
assert st == 200, st
if "--probe-only" in sys.argv:
    print("probe-only; suite job untouched")
    sys.exit(0)

# ---- full suite job ----------------------------------------------------------
cfg = get_config("nova-fox-e2e-demo35")
cfg = cfg.replace("/home/wbic16/nf-env/areas/demo35/engine/integration", AREA)
cfg = cfg.replace("NF_PORT=9419", "NF_PORT=9420")
cfg = re.sub(r"<description>.*?</description>",
             "<description>Nova Fox demo43 (P-1 mutable subspace geometry) full e2e suite (cdp_test3.mjs). Judge against the inherited baseline named set (79 passed / 8 failed: 7 portal-crossing legs + the harness page-exception abort) — any NEW failure name is a blocker.</description>",
             cfg, flags=re.S)
st = create("nova-fox-e2e-demo43", cfg)
if st == 400:
    h = crumb()
    r = urllib.request.Request(BASE + "/job/nova-fox-e2e-demo43/config.xml",
                               data=cfg.encode(), method="POST")
    r.add_header("Authorization", AUTH)
    r.add_header("Content-Type", "text/xml")
    for k, v in h.items():
        r.add_header(k, v)
    try:
        with urllib.request.urlopen(r, timeout=60) as resp:
            print("suite config update:", resp.status)
    except urllib.error.HTTPError as e:
        print("suite config update:", e.code, e.read().decode()[:120])
print("done")
