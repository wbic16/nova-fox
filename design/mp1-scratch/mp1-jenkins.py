#!/usr/bin/env python3
"""Create + trigger the MP-1 Jenkins job via REST as builders.
Follows the p6-jenkins.py pattern: credentials are read from
/root/ldap-credentials.txt (run with sudo) and never printed.
No disk job creation, no Jenkins restart. The job's shell is
mp1-job.sh, read from ~/mp1-files at create time."""
import base64, json, sys, urllib.request, urllib.error

creds = {}
for line in open("/root/ldap-credentials.txt"):
    if ":" in line and not line.strip().startswith("#"):
        k, v = line.split(":", 1)
        creds[k.strip()] = v.strip()
dn = creds.get("builders_dn", "")
user = dn.split("=", 1)[1].split(",", 1)[0] if "=" in dn else "builders"
secret = <redacted>
assert secret, "no builders secret found"
BASE = "http://100.88.154.1:8080"
auth = base64.b64encode(f"{user}:{secret}".encode()).decode()

def req(method, path, data=None, ctype=None, crumb=None):
    r = urllib.request.Request(BASE + path, data=data, method=method)
    r.add_header("Authorization", "Basic " + auth)
    if crumb:
        r.add_header("Jenkins-Crumb", crumb)
    if ctype:
        r.add_header("Content-Type", ctype)
    try:
        with urllib.request.urlopen(r, timeout=30) as resp:
            return resp.status, resp.read().decode("utf-8", "replace")
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode("utf-8", "replace")

status, body = req("GET", "/crumbIssuer/api/json")
crumb = json.loads(body)["crumb"] if status == 200 else None

def job_xml(desc, command):
    esc = (command.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;"))
    return f"""<?xml version="1.1" encoding="UTF-8"?><project>
  <actions/>
  <description>{desc}</description>
  <keepDependencies>false</keepDependencies>
  <properties/>
  <scm class="hudson.scm.NullSCM"/>
  <assignedNode>built-in</assignedNode>
  <canRoam>false</canRoam>
  <disabled>false</disabled>
  <blockBuildWhenDownstreamBuilding>false</blockBuildWhenDownstreamBuilding>
  <blockBuildWhenUpstreamBuilding>false</blockBuildWhenUpstreamBuilding>
  <triggers/>
  <concurrentBuild>false</concurrentBuild>
  <builders>
    <hudson.tasks.Shell>
      <command>{esc}</command>
      <configuredLocalRules/>
    </hudson.tasks.Shell>
  </builders>
  <publishers/>
  <buildWrappers/>
</project>"""

NAME = "nova-fox-e2e-mp1"
DESC = ("Nova Fox MP-1 (multiplayer launch-day attempt) gate: fresh MP-1 gateway "
        "instances + TEST tokens, relay unit pins, the game unit suite, the "
        "two-client probe (presence, strength in numbers, the pulse heals, "
        "households), and the full cdp_test3 suite judged against the 79/8 "
        "baseline named set.")

mode = sys.argv[1] if len(sys.argv) > 1 else "create"
if mode == "create":
    cmd = open("/home/wbic16/mp1-files/mp1-job.sh").read()
    s, _ = req("GET", f"/job/{NAME}/api/json")
    if s == 200:
        s, b = req("POST", f"/job/{NAME}/doDelete", crumb=crumb)
        print(f"{NAME}: deleted existing -> {s}")
    s, b = req("POST", f"/createItem?name={NAME}",
               data=job_xml(DESC, cmd).encode(), ctype="application/xml", crumb=crumb)
    print(f"{NAME}: createItem -> {s} {b[:120]}")
elif mode == "trigger":
    s, b = req("POST", f"/job/{NAME}/build", crumb=crumb)
    print(f"{NAME}: build trigger -> {s}")
elif mode == "status":
    s, b = req("GET", f"/job/{NAME}/lastBuild/api/json")
    if s == 200:
        d = json.loads(b)
        print(f"{NAME} #{d.get('number')}: building={d.get('building')} result={d.get('result')}")
    else:
        print(f"{NAME}: status -> {s}")
elif mode == "console":
    s, b = req("GET", f"/job/{NAME}/lastBuild/consoleText")
    print(b[-9000:] if s == 200 else f"console -> {s}")
