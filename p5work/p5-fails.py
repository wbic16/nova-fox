import subprocess, urllib.request, urllib.error, base64, sys

tok = subprocess.run(["sudo", "-n", "cat", "/root/ldap-credentials.txt"],
                     capture_output=True, text=True).stdout
token = None
for line in tok.splitlines():
    if "builders_api_token:" in line:
        token = line.split(":", 1)[1].strip()
auth = base64.b64encode(f"builders:{token}".encode()).decode()

def console(job, build="lastBuild"):
    r = urllib.request.Request(f"http://100.88.154.1:8080/job/{job}/{build}/consoleText")
    r.add_header("Authorization", "Basic " + auth)
    try:
        with urllib.request.urlopen(r, timeout=60) as resp:
            return resp.read().decode("utf-8", "replace")
    except urllib.error.HTTPError as e:
        return f"<HTTP {e.code}>"

for job in ["nova-fox-e2e-p5realms-full", "nova-fox-e2e-p2dig"]:
    text = console(job)
    fails = sorted({ln.strip()[5:].split("  ")[0].strip()
                    for ln in text.splitlines() if ln.strip().startswith("FAIL")})
    summary = [ln.strip() for ln in text.splitlines() if "passed," in ln and "failed" in ln]
    print(f"=== {job}: {summary[-1] if summary else '?'}")
    for f in fails:
        print("  FAIL:", f)
