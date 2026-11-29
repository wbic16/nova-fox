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

s, cfg = req("GET", "/job/nova-fox-e2e-p5realms/config.xml")
print("GET config:", s, "chars:", len(cfg))
print("port in current config:", "9425" in cfg, "9442" in cfg)
if "NF_PORT=9425" in cfg:
    cfg2 = cfg.replace("NF_PORT=9425", "NF_PORT=9442")
    status, body = req("GET", "/crumbIssuer/api/json")
    crumb = json.loads(body)
    hdr = {crumb["crumbRequestField"]: crumb["crumb"]}
    s2, b2 = req("POST", "/job/nova-fox-e2e-p5realms/config.xml",
                 data=cfg2.encode(), ctype="text/xml", extra=hdr)
    print("POST minimal-diff update:", s2)
    s3, cfg3 = req("GET", "/job/nova-fox-e2e-p5realms/config.xml")
    print("verify port now:", "NF_PORT=9442" in cfg3)
