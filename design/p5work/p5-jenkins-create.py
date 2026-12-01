import re, subprocess, sys, urllib.request, urllib.error, base64, json, time

tok = subprocess.run(["sudo", "-n", "cat", "/root/ldap-credentials.txt"],
                     capture_output=True, text=True).stdout
m = re.search(r"builders_api_token:\s*(\S+)", tok)
if not m:
    print("NO TOKEN"); sys.exit(1)
auth = base64.b64encode(f"builders:{m.group(1)}".encode()).decode()
BASE = "http://100.88.154.1:8080"

def req(method, path, data=None, ctype=None, extra=None):
    r = urllib.request.Request(BASE + path, data=data, method=method)
    r.add_header("Authorization", "Basic " + auth)
    if ctype: r.add_header("Content-Type", ctype)
    if extra:
        for k, v in extra.items(): r.add_header(k, v)
    try:
        with urllib.request.urlopen(r, timeout=30) as resp:
            return resp.status, resp.read().decode("utf-8", "replace"), resp.headers
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode("utf-8", "replace"), e.headers

# crumb
status, body, _ = req("GET", "/crumbIssuer/api/json")
crumb = json.loads(body) if status == 200 else {}
crumb_hdr = {crumb["crumbRequestField"]: crumb["crumb"]} if crumb else {}
print("crumb:", "ok" if crumb else f"none (status {status})")

for name, path in [("nova-fox-e2e-p5realms-probe", "/home/wbic16/p5-jenkins/job-p5-probe.xml"),
                   ("nova-fox-e2e-p5realms", "/home/wbic16/p5-jenkins/job-p5-full.xml")]:
    s, _, _ = req("GET", f"/job/{name}/api/json")
    if s == 200:
        print(name, "already exists")
        continue
    xml = open(path, "rb").read()
    s, b, _ = req("POST", f"/createItem?name={name}", data=xml,
                  ctype="text/xml", extra=crumb_hdr)
    print(name, "create ->", s, b[:120].replace("\n", " "))

# trigger the probe
s, b, h = req("POST", "/job/nova-fox-e2e-p5realms-probe/build", extra=crumb_hdr)
print("probe trigger ->", s, "queue:", h.get("Location", "") if h else "")
