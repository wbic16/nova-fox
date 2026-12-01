import subprocess, sys, urllib.request, urllib.error, base64, json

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
            return resp.status, resp.read().decode("utf-8", "replace"), resp.headers
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode("utf-8", "replace"), e.headers

status, body, _ = req("GET", "/crumbIssuer/api/json")
crumb = json.loads(body) if status == 200 else {}
crumb_hdr = {crumb["crumbRequestField"]: crumb["crumb"]} if crumb else {}

for name, path in [("nova-fox-e2e-p5realms-probe", "/home/wbic16/p5-jenkins/job-p5-probe.xml"),
                   ("nova-fox-e2e-p5realms", "/home/wbic16/p5-jenkins/job-p5-full.xml")]:
    xml = open(path, "rb").read()
    s, b, _ = req("POST", f"/job/{name}/config.xml", data=xml, ctype="text/xml", extra=crumb_hdr)
    print(name, "config update ->", s)

s, b, h = req("POST", "/job/nova-fox-e2e-p5realms-probe/build", extra=crumb_hdr)
print("probe trigger ->", s, h.get("Location", "") if h else "")
