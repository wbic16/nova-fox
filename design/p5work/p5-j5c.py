import subprocess, urllib.request, urllib.error, base64, json, re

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
xml = open("/home/wbic16/p5-jenkins/job-p5-full.xml", "rb").read()
s, b = req("POST", "/job/nova-fox-e2e-p5realms/config.xml", data=xml, ctype="text/xml", extra=hdr)
print("status:", s, "body chars:", len(b))
text = re.sub(r"<[^>]+>", " ", b)
text = re.sub(r"\s+", " ", text)
i = text.lower().find("error")
print(text[max(0, i - 100):i + 600] if i >= 0 else text[:600])
