#!/usr/bin/env python3
import re, subprocess, urllib.request, urllib.error, base64, json

BASE = "http://100.88.154.1:8080"
creds = subprocess.run(["sudo", "-n", "cat", "/root/ldap-credentials.txt"],
                       capture_output=True, text=True).stdout
token = re.search(r"builders_api_token:\s*(\S+)", creds).group(1)
AUTH = "Basic " + base64.b64encode(f"builders:{token}".encode()).decode()

def call(method, path, data=None, extra=None):
    r = urllib.request.Request(BASE + path, data=data, method=method)
    r.add_header("Authorization", AUTH)
    if extra:
        for k, v in extra.items():
            r.add_header(k, v)
    try:
        with urllib.request.urlopen(r, timeout=60) as resp:
            return resp.status, resp.read().decode("utf-8", "replace")
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode("utf-8", "replace")

st, cfg = call("GET", "/job/nova-fox-e2e-demo43-probe/config.xml")
print("GET config:", st, len(cfg))
st, body = call("GET", "/crumbIssuer/api/json")
d = json.loads(body)
crumb = {d["crumbRequestField"]: d["crumb"]}
st, body = call("POST", "/job/nova-fox-e2e-demo43-probe/config.xml",
                data=cfg.encode(),
                extra={"Content-Type": "text/xml", **crumb})
print("POST same config back:", st)
print(re.sub(r"<[^>]+>", " ", body)[:400])
