import subprocess, urllib.request, urllib.error, base64, json

tok = subprocess.run(["sudo", "-n", "cat", "/root/ldap-credentials.txt"],
                     capture_output=True, text=True).stdout
token = None
for line in tok.splitlines():
    if "builders_api_token:" in line:
        token = line.split(":", 1)[1].strip()
auth = base64.b64encode(f"builders:{token}".encode()).decode()
BASE = "http://100.88.154.1:8080"

def req(method, path, data=None, ctype=None, extra=None):
    r = urllib.request.Request(BASE + path, data=data, method=method)
    r.add_header("Authorization", "Basic " + auth)
    if ctype: r.add_header("Content-Type", ctype)
    if extra:
        for k, v in extra.items(): r.add_header(k, v)
    try:
        with urllib.request.urlopen(r, timeout=30) as resp:
            return resp.status, resp.read().decode("utf-8", "replace")
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode("utf-8", "replace")

status, body = req("GET", "/crumbIssuer/api/json")
crumb = json.loads(body)
hdr = {crumb["crumbRequestField"]: crumb["crumb"]}
s, cfg = req("GET", "/job/nova-fox-e2e-p5realms-probe/config.xml")
s2, b2 = req("POST", "/job/nova-fox-e2e-p5realms-probe/config.xml",
             data=cfg.encode(), ctype="text/xml", extra=hdr)
print("probe job identity update:", s2)
s3, api = req("GET", "/job/nova-fox-e2e-p5realms/api/json")
import json as j
d = j.loads(api)
print("full job exists:", s3 == 200, "buildable:", d.get("buildable"), "in queue:", d.get("inQueue"))
