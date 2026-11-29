import subprocess, sys, urllib.request, urllib.error, base64, json

job = sys.argv[1]
tok = subprocess.run(["sudo", "-n", "cat", "/root/ldap-credentials.txt"],
                     capture_output=True, text=True).stdout
token = None
for line in tok.splitlines():
    if "builders_api_token:" in line:
        token = line.split(":", 1)[1].strip()
if not token:
    print("NO TOKEN"); sys.exit(1)
auth = base64.b64encode(f"builders:{token}".encode()).decode()
BASE = "http://100.88.154.1:8080"

def get(path):
    r = urllib.request.Request(BASE + path)
    r.add_header("Authorization", "Basic " + auth)
    try:
        with urllib.request.urlopen(r, timeout=30) as resp:
            return resp.status, resp.read().decode("utf-8", "replace")
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode("utf-8", "replace")

s, b = get(f"/job/{job}/lastBuild/api/json")
if s != 200:
    print("no build yet", s); sys.exit(0)
d = json.loads(b)
print("build", d.get("number"), "building:", d.get("building"), "result:", d.get("result"))
if not d.get("building") and d.get("result"):
    s, console = get(f"/job/{job}/lastBuild/consoleText")
    lines = console.splitlines()
    print("--- console tail ---")
    print("\n".join(lines[-45:]))
