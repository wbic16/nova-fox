#!/bin/bash
# nf-jenkins — run the Nova Fox e2e template job while the Jenkins REST trigger is down.
# Why this exists: Jenkins' security realm is LDAP (dc=mirrorborn,dc=us) and the directory
# has no 'admin' entry, so every token-authenticated API call 500s
# (UsernameNotFoundException). Until that realm is fixed (a separate task), the estate
# pattern is: disk-install a one-shot copy of the template with a TimerTrigger a few
# minutes out, then restart Jenkins to load it.
# This script REFUSES to restart Jenkins while a build is running.
# Usage: nf-jenkins.sh run <TREE> [MODE=full|smoke] [COMMIT=any|<sha-prefix>]
# Prints the one-shot job name. Use nf-jenkins-wait.sh <TREE> to collect the result.
set -eu
JOBS="/var/lib/jenkins/jobs"
TPL="$JOBS/nova-fox-e2e-template/config.xml"
[ -f "$TPL" ] || { echo "template job not installed: $TPL" >&2; exit 2; }
cmd="${1:-}"
[ "$cmd" = "run" ] || { echo "usage: nf-jenkins.sh run <TREE> [MODE] [COMMIT]" >&2; exit 2; }
TREE="${2:?tree required}"; MODE="${3:-full}"; COMMIT="${4:-any}"
running=$(grep -l '<building>true</building>' "$JOBS"/*/builds/*/build.xml 2>/dev/null | head -1 || true)
if [ -n "$running" ]; then
  echo "REFUSED: a Jenkins build is currently running ($running); not restarting." >&2
  exit 6
fi
name="nova-fox-e2e-run-${TREE}-$(date +%H%M%S)"
fire=$(python3 -c 'import datetime; t = datetime.datetime.now() + datetime.timedelta(minutes=4); print(f"{t.minute} {t.hour} {t.day} {t.month} *")')
python3 - "$TPL" "$TREE" "$MODE" "$COMMIT" "$fire" > "/tmp/$name.xml" <<'PYEOF'
import sys, re
tpl, tree, mode, commit, fire = sys.argv[1:6]
x = open(tpl).read()
def set_default(x, name, val):
    pat = re.compile(r'(<name>' + name + r'</name>.*?<defaultValue>)([^<]*)(</defaultValue>)', re.S)
    return pat.sub(lambda m: m.group(1) + val + m.group(3), x, count=1)
x = set_default(x, 'TREE', tree)
x = set_default(x, 'MODE', mode)
x = set_default(x, 'COMMIT', commit)
trig = ('<triggers><hudson.triggers.TimerTrigger><spec>%s</spec>'
        '</hudson.triggers.TimerTrigger></triggers>') % fire
assert '<triggers/>' in x, 'template has no empty <triggers/> to replace'
x = x.replace('<triggers/>', trig)
sys.stdout.write(x)
PYEOF
sudo mkdir -p "$JOBS/$name"
sudo cp "/tmp/$name.xml" "$JOBS/$name/config.xml"
sudo chown -R jenkins:jenkins "$JOBS/$name"
rm -f "/tmp/$name.xml"
echo "one-shot job: $name (TREE=$TREE MODE=$MODE COMMIT=$COMMIT)"
echo "timer spec: $fire (fires once, ~4 min out)"
sudo systemctl restart jenkins
echo "jenkins restarted to load the job; builds appear under $JOBS/$name/builds/"
