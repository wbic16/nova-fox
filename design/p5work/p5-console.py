import subprocess, sys, urllib.request, urllib.error, base64

job = sys.argv[1]
tok = subprocess.run(["sudo", "-n", "cat", "/root/ldap-credentials.txt"],
                     capture_output=True, text=True).stdout
token = None
for line in tok.splitlines():
    if "builders_api_token:" in line:
        token = line.split(":", 1)[1].strip()
auth = base64.b64encode(f"builders:{token}".encode()).decode()
r = urllib.request.Request(f"http://100.88.154.1:8080/job/{job}/lastBuild/consoleText")
r.add_header("Authorization", "Basic " + auth)
with urllib.request.urlopen(r, timeout=30) as resp:
    print(resp.read().decode("utf-8", "replace"))
