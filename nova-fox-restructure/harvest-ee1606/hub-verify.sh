#!/bin/bash
set +e
echo "=== HOST / DATE ==="; hostname; date -u; date
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || { echo NO_NF_REPO; exit 0; }
echo "=== GIT ==="
git fetch origin 2>&1; echo "fetch_exit:$?"
echo "branch: $(git rev-parse --abbrev-ref HEAD)"
echo "HEAD: $(git rev-parse HEAD)"
echo "origin/exo: $(git rev-parse origin/exo)"
echo "ls-remote exo:"; git ls-remote origin refs/heads/exo
echo "log1: $(git log -1 --oneline)"
echo "subject: $(git log -1 --format=%s)"
echo "tracked_dirty_count: $(git status --porcelain | grep -v '^??' | wc -l)"
echo "porcelain:"; git status --porcelain | head -40
echo "=== REBASE-NEEDED top-level md ==="
total=0; for f in *.md; do c=$(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null); echo "$f:$c"; total=$((total+c)); done; echo "REBASE_TOTAL:$total"
echo "=== DEMO TREES on HEAD ==="
git ls-tree --name-only HEAD builds/ | sort -V | tail -10
HIGHEST=$(git ls-tree --name-only HEAD builds/ | sort -V | tail -1); echo "HIGHEST:$HIGHEST"
echo "=== HIGHEST index ==="
if [ -f "$HIGHEST/index.html" ]; then sha256sum "$HIGHEST/index.html"; wc -c "$HIGHEST/index.html"; echo "NF total:"; grep -o 'NF_SHIP_EE' "$HIGHEST/index.html" | wc -l; echo "NF valued:"; grep -o 'NF_SHIP_EE:[0-9]*' "$HIGHEST/index.html" | sort | uniq -c; else echo "no index in worktree for $HIGHEST"; git show "HEAD:$HIGHEST/index.html" > /tmp/highest-index.html; sha256sum /tmp/highest-index.html; wc -c /tmp/highest-index.html; grep -o 'NF_SHIP_EE:[0-9]*' /tmp/highest-index.html | sort | uniq -c; fi
echo "=== IDEA DOOR markers in highest ==="
F="$HIGHEST/index.html"; [ -f "$F" ] || F=/tmp/highest-index.html
for pat in ideaCoord '1.1.1/1.1.7' '#ideas' 'idea-door' 'ideaDoor'; do echo "$pat: $(grep -o -F "$pat" "$F" | wc -l)"; done
echo "idea_case_insensitive: $(grep -o -i 'idea' "$F" | wc -l)"
echo "=== ALL REMOTE BRANCHES (ls-remote heads) ==="
git ls-remote origin 'refs/heads/*' | sort -k2
echo "=== QG branches specifically ==="
git ls-remote origin 'refs/heads/*qg*' 'refs/heads/ee15*' 'refs/heads/ee16*'
echo "=== JENKINS read-only ==="
python3 - <<'PY'
import subprocess, json, urllib.request, base64, re
tok=None
try:
    out=subprocess.check_output(['sudo','-n','cat','/root/ldap-credentials.txt'], text=True)
    m=re.search(r'builders_api_token:\s*(\S+)', out)
    if m: tok=m.group(1).strip()
except Exception as e: print("token_read_error:", e)
print("TOKEN_LEN:", len(tok) if tok else 0)
if tok:
    auth=base64.b64encode(f"builders:{tok}".encode()).decode()
    def getj(path):
        req=urllib.request.Request(f"http://100.88.154.1:8080/{path}", headers={"Authorization": f"Basic {auth}"})
        return json.load(urllib.request.urlopen(req, timeout=25))
    def gett(path):
        req=urllib.request.Request(f"http://100.88.154.1:8080/{path}", headers={"Authorization": f"Basic {auth}"})
        return urllib.request.urlopen(req, timeout=25).read().decode('utf-8','replace')
    try:
        job=getj("job/nova-fox-e2e/api/json")
        for k in ('lastBuild','lastCompletedBuild','lastSuccessfulBuild','lastFailedBuild','lastUnsuccessfulBuild'):
            v=job.get(k); print(f"job {k}:", v.get('number') if v else None, v.get('result') if v else None)
        print("job nextBuildNumber:", job.get('nextBuildNumber'))
    except Exception as e: print("job api ERROR", repr(e))
    try:
        lb=getj("job/nova-fox-e2e/lastBuild/api/json")
        print("lastBuild number:", lb.get('number'), "result:", lb.get('result'), "building:", lb.get('building'), "duration:", lb.get('duration'), "timestamp:", lb.get('timestamp'))
    except Exception as e: print("lastBuild ERROR", repr(e))
    try:
        ls=getj("job/nova-fox-e2e/lastSuccessfulBuild/api/json")
        n=ls.get('number'); print("lastSuccessful number:", n, "result:", ls.get('result'))
        console=gett(f"job/nova-fox-e2e/{n}/consoleText")
        open('/tmp/jenkins-lastsuccess-console.txt','w').write(console)
        print("console_bytes:", len(console.encode()))
        print("console_tail:", repr(console[-600:]))
    except Exception as e: print("lastSuccessful/console ERROR", repr(e))
PY
echo "=== CONSOLE ANALYSIS ==="
if [ -f /tmp/jenkins-lastsuccess-console.txt ]; then
  wc -c /tmp/jenkins-lastsuccess-console.txt
  grep -E "[0-9]+ passed|[0-9]+ failed|Finished:" /tmp/jenkins-lastsuccess-console.txt | tail -10
  echo "FAIL_count: $(grep -c 'FAIL' /tmp/jenkins-lastsuccess-console.txt)"
  grep -n 'FAIL' /tmp/jenkins-lastsuccess-console.txt | head -40
  echo "--- fox-vision ---"; grep -n -i 'fox-vision' /tmp/jenkins-lastsuccess-console.txt | head -20
  echo "--- menu-gate ---"; grep -n -i 'menu-gate' /tmp/jenkins-lastsuccess-console.txt | head -20
  echo "--- rift-slope/slope ---"; grep -n -i 'rift-slope\|slope' /tmp/jenkins-lastsuccess-console.txt | head -30
  echo "--- crossed ---"; grep -n 'crossed' /tmp/jenkins-lastsuccess-console.txt | head -20
  cp /tmp/jenkins-lastsuccess-console.txt ~/nf-jenkins-console-ee1606.txt 2>/dev/null; ls -l ~/nf-jenkins-console-ee1606.txt
fi
echo "=== AWSBOX via hub route ==="
timeout 90 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'bash -s' <<'AWS'
set +e
hostname; date -u
echo "--- STAGING ---"
cd ~/fox-phext-launch/site || { echo NO_STAGING; exit 0; }
ls -l index.html nova-fox-full.html 2>&1; sha256sum index.html nova-fox-full.html 2>&1
echo "staging index NF:"; grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
echo "staging full NF:"; grep -o 'NF_SHIP_EE:[0-9]*' nova-fox-full.html | sort | uniq -c
echo "assets dirs:"; ls assets/ 2>&1 | tail -20
for d in assets/*/; do echo "$d files: $(find "$d" -type f | wc -l)"; done | tail -5
echo "--- WEBROOT ---"
cd /sites/web/fox.phext.io || { echo NO_WEBROOT; exit 0; }
sha256sum index.html nova-fox-full.html 2>&1
echo "webroot index NF:"; grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
echo "webroot full NF:"; grep -o 'NF_SHIP_EE:[0-9]*' nova-fox-full.html | sort | uniq -c
echo "webroot assets:"; ls assets/ 2>&1 | tail -20
AWS
echo "awsbox_ssh_exit:$?"
