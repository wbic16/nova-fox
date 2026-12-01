import re, subprocess, sys, time, urllib.request, base64, json
from xml.sax.saxutils import escape

cred = subprocess.run(["sudo", "cat", "/root/ldap-credentials.txt"],
                      capture_output=True, text=True).stdout
token = re.search(r"^builders_api_token:\s*(\S+)", cred, re.M).group(1)
AUTH = "Basic " + base64.b64encode(f"builders:{token}".encode()).decode()
BASE = "http://100.88.154.1:8080"
JOB = "nova-fox-e2e-t3lite"

def req(method, path, data=None, ctype=None, crumb=None):
    r = urllib.request.Request(BASE + path, data=data, method=method)
    r.add_header("Authorization", AUTH)
    if crumb: r.add_header("Jenkins-Crumb", crumb)
    if ctype: r.add_header("Content-Type", ctype)
    try:
        with urllib.request.urlopen(r, timeout=30) as resp:
            return resp.status, resp.read()
    except urllib.error.HTTPError as e:
        return e.code, e.read()

st, body = req("GET", "/crumbIssuer/api/json")
crumb = json.loads(body)["crumb"] if st == 200 else None

shell = r"""#!/bin/bash
set -u
cd /home/wbic16/nf-env/areas/t3lite/builds/demo57 || exit 99
echo "=== T-3 gates host=$(hostname) date=$(date -Is) ==="
sha256sum lite.html index.html assets/1081/nova-fox.phext.gz assets/1081/manifest.json
CHROME_BIN=$(find /home/wbic16/.cache/ms-playwright -maxdepth 4 -name chrome -type f 2>/dev/null | sort | tail -n 1)
echo "CHROME_BIN=$CHROME_BIN"
RC=0
echo "--- probe-t3 (loader legs A/B) ---"
NF_CHROME="$CHROME_BIN" NF_PORT=9433 NF_HTTP_PORT=8491 timeout 420 node probe-t3.mjs 2>&1 | tee /tmp/t3-probe.log
[ ${PIPESTATUS[0]} = 0 ] || RC=1
echo "--- lite_e2e (legs A/B/D/T) ---"
(python3 -m http.server 8489 --bind 127.0.0.1 >/tmp/t3-http.log 2>&1 & echo $! > /tmp/t3-http.pid)
sleep 1
NF_CHROME="$CHROME_BIN" NF_PORT=9434 NF_LITE_URL=http://127.0.0.1:8489/lite.html NF_FULL_URL=http://127.0.0.1:8489/index.html timeout 600 node lite_e2e.mjs 2>&1 | tee /tmp/t3-lite.log
[ ${PIPESTATUS[0]} = 0 ] || RC=1
kill $(cat /tmp/t3-http.pid) 2>/dev/null
echo "--- full suite (cdp_test3 on Full, named-set evidence) ---"
NF_CHROME="$CHROME_BIN" NF_PORT=9435 timeout 1500 node cdp_test3.mjs > /tmp/t3-full.log 2>&1
echo "cdp exit: $?"
tail -3 /tmp/t3-full.log
echo "--- full suite failure names ---"
grep "^FAIL" /tmp/t3-full.log || echo "(none)"
echo "T3_RC=$RC"
[ "$RC" = 0 ]
"""

config = f"""<?xml version='1.1' encoding='UTF-8'?>
<project>
  <actions/>
  <description>Nova Fox T-3 gate: Lite loader + phext.gz package (probe-t3 legs A/B, lite_e2e legs A/B/D/T, full cdp_test3 named-set evidence). Jenkins only (Will, 2026-11-26). Area tree builds/demo57 in nf-env t3lite.</description>
  <keepDependencies>false</keepDependencies>
  <properties/>
  <scm class="hudson.scm.NullSCM"/>
  <canRoam>false</canRoam>
  <assignedNode>built-in</assignedNode>
  <disabled>false</disabled>
  <blockBuildWhenDownstreamBuilding>false</blockBuildWhenDownstreamBuilding>
  <blockBuildWhenUpstreamBuilding>false</blockBuildWhenUpstreamBuilding>
  <triggers/>
  <concurrentBuild>false</concurrentBuild>
  <builders>
    <hudson.tasks.Shell>
      <command>{escape(shell)}</command>
    </hudson.tasks.Shell>
  </builders>
  <publishers/>
  <buildWrappers/>
</project>
"""

st, _ = req("GET", f"/job/{JOB}/api/json")
if st == 404:
    st, body = req("POST", f"/createItem?name={JOB}", config.encode(), "application/xml", crumb)
    print("createItem:", st)
    assert st in (200, 201), body[:200]
else:
    print("job exists:", st)

st, body = req("POST", f"/job/{JOB}/build", None, None, crumb)
print("trigger:", st)
assert st in (200, 201, 302), body[:200]

for i in range(240):
    time.sleep(10)
    st, body = req("GET", f"/job/{JOB}/lastBuild/api/json")
    if st != 200: continue
    d = json.loads(body)
    if not d.get("building"):
        print("RESULT:", d.get("result"), "build", d.get("number"), "duration_ms", d.get("duration"))
        st2, console = req("GET", f"/job/{JOB}/{d.get('number')}/consoleText")
        text = console.decode("utf-8", "replace")
        print("----- console tail -----")
        print("\n".join(text.splitlines()[-80:]))
        sys.exit(0 if d.get("result") == "SUCCESS" else 1)
print("TIMEOUT waiting for build")
sys.exit(2)
