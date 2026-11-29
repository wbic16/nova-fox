import subprocess, urllib.request, urllib.error, base64

tok = subprocess.run(["sudo", "-n", "cat", "/root/ldap-credentials.txt"],
                     capture_output=True, text=True).stdout
token = None
for line in tok.splitlines():
    if "builders_api_token:" in line:
        token = line.split(":", 1)[1].strip()
auth = base64.b64encode(f"builders:{token}".encode()).decode()

def fails(job):
    r = urllib.request.Request(f"http://100.88.154.1:8080/job/{job}/lastBuild/consoleText")
    r.add_header("Authorization", "Basic " + auth)
    with urllib.request.urlopen(r, timeout=60) as resp:
        text = resp.read().decode("utf-8", "replace")
    names = sorted({ln.strip()[5:].split("  ")[0].strip()
                    for ln in text.splitlines() if ln.strip().startswith("FAIL")})
    summary = [ln.strip() for ln in text.splitlines() if "passed," in ln and "failed" in ln]
    return names, (summary[-1] if summary else "?")

mine, ms = fails("nova-fox-e2e-p5realms-full")
ctrl, cs = fails("nova-fox-e2e-p5base-full")
print("P-5 run:", ms, f"({len(mine)} names)")
print("control :", cs, f"({len(ctrl)} names)")
print("\n-- in P-5 run but NOT in control:")
for f in sorted(set(mine) - set(ctrl)): print("  ONLY-MINE:", f)
print("\n-- in control but NOT in P-5 run:")
for f in sorted(set(ctrl) - set(mine)): print("  ONLY-CTRL:", f)
print("\n-- shared:")
for f in sorted(set(mine) & set(ctrl)): print("  BOTH:", f)
