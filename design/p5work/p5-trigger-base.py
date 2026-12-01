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
            return resp.status, resp.read().decode("utf-8", "replace"), resp.headers
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode("utf-8", "replace"), e.headers

status, body, _ = req("GET", "/crumbIssuer/api/json")
crumb = json.loads(body)
hdr = {crumb["crumbRequestField"]: crumb["crumb"]}
s, _, _ = req("GET", "/job/nova-fox-e2e-p5base-full/api/json")
if s == 200:
    print("control job already exists")
else:
    xml = open("/home/wbic16/p5-jenkins/job-p5-base.xml", "rb").read()
    s, b, _ = req("POST", "/createItem?name=nova-fox-e2e-p5base-full",
                  data=xml, ctype="text/xml", extra=hdr)
    print("create control job ->", s)
s, b, h = req("POST", "/job/nova-fox-e2e-p5base-full/build", extra=hdr)
print("control trigger ->", s, h.get("Location", "") if h else "")
