#!/bin/bash
# Verify stamp singularity, then create the three demo35 Jenkins jobs
# via REST as builders and trigger the probe job.
set -u
A=/home/wbic16/nf-env/areas/demo35/engine/integration
echo "stamp in Full: $(grep -o 'NF_SHIP_EE:[0-9]*' $A/index.html | wc -l) occurrence(s): $(grep -o 'NF_SHIP_EE:[0-9]*' $A/index.html)"
echo "stamp in Lite: $(grep -o 'NF_SHIP_EE:[0-9]*' $A/lite.html | wc -l) occurrence(s): $(grep -o 'NF_SHIP_EE:[0-9]*' $A/lite.html)"

TOK=$(sudo grep 'builders_api_token' /root/ldap-credentials.txt | awk '{print $2}')
J=http://100.88.154.1:8080
CRUMB=$(curl -s -u "builders:$TOK" "$J/crumbIssuer/api/json" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d["crumbRequestField"]+":"+d["crumb"])')
echo "crumb acquired: ${CRUMB%%:*}"

mkjob() {
  local name="$1" desc="$2" cmd="$3"
  if curl -s -u "builders:$TOK" "$J/job/$name/api/json" | grep -q '"name"'; then
    echo "job $name already exists — leaving it as-is"
    return 0
  fi
  cat > /tmp/$name.xml <<EOF
<?xml version="1.1" encoding="UTF-8"?>
<project>
  <actions/>
  <description>$desc</description>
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
      <command>$cmd</command>
      <configuredLocalRules/>
    </hudson.tasks.Shell>
  </builders>
  <publishers/>
  <buildWrappers/>
</project>
EOF
  local code=$(curl -s -o /tmp/$name.create.out -w '%{http_code}' -u "builders:$TOK" -H "$CRUMB" -H 'Content-Type: text/xml' --data-binary @/tmp/$name.xml "$J/createItem?name=$name")
  echo "create $name -> HTTP $code"
}

AREA=/home/wbic16/nf-env/areas/demo35/engine/integration
mkjob nova-fox-e2e-demo35-probe \
  "Nova Fox demo35 EE 1037 batch probe (REST-created; builders identity). Runs in the nf-env demo35 AREA: builds/demo35 in nf-repo is the dev loop's live tree (collision of record, FEEDBACK-1037-REPORT.md)." \
  "#!/bin/bash
set -u
cd $AREA || exit 99
echo &quot;=== nova-fox-e2e-demo35-probe host=\$(hostname) date=\$(date -Is) ===&quot;
CHROME_BIN=\$(find /home/wbic16/.cache/ms-playwright -maxdepth 4 -name chrome -type f 2&gt;/dev/null | sort | tail -n 1)
NF_CHROME=&quot;\$CHROME_BIN&quot; NF_PORT=9417 timeout 1500 node probe-1037.mjs 2&gt;&amp;1 | tee /tmp/nova-fox-e2e-demo35-probe.log
exit \${PIPESTATUS[0]}
"

mkjob nova-fox-e2e-demo35 \
  "Nova Fox demo35 full suite (cdp_test3.mjs) — baseline-identical gate (79/8 named set). Runs in the nf-env demo35 area (see probe job note)." \
  "#!/bin/bash
set -u
cd $AREA || exit 99
echo &quot;=== nova-fox-e2e-demo35 (full suite, demo35 area) host=\$(hostname) date=\$(date -Is) ===&quot;
CHROME_BIN=\$(find /home/wbic16/.cache/ms-playwright -maxdepth 4 -name chrome -type f 2&gt;/dev/null | sort | tail -n 1)
echo &quot;chrome: \$CHROME_BIN&quot;
NF_CHROME=&quot;\$CHROME_BIN&quot; NF_PORT=9419 timeout 2400 node cdp_test3.mjs 2&gt;&amp;1 | tee /tmp/nova-fox-e2e-demo35.log
exit \${PIPESTATUS[0]}
"

mkjob nova-fox-e2e-demo35-lite \
  "Nova Fox demo35 Lite-probe gate (legs A/B/D/T) — Jenkins only (Will, 2026-11-26). Runs in the nf-env demo35 area (see probe job note)." \
  "#!/bin/bash
set -u
cd $AREA || exit 99
echo &quot;=== nova-fox-e2e-demo35-lite host=\$(hostname) date=\$(date -Is) ===&quot;
sha256sum index.html lite.html assets/*/manifest.json
CHROME_BIN=\$(find /home/wbic16/.cache/ms-playwright -maxdepth 4 -name chrome -type f 2&gt;/dev/null | sort | tail -n 1)
echo &quot;CHROME_BIN=\$CHROME_BIN&quot;
echo &quot;--- unit ---&quot;
node test3.mjs 2&gt;&amp;1 | tail -2
echo &quot;--- Lite probe (legs A/B/D/T) ---&quot;
(python3 -m http.server 8481 --bind 127.0.0.1 &gt;/tmp/nf35-http.log 2&gt;&amp;1 &amp; echo \$! &gt; /tmp/nf35-http.pid)
sleep 1
NF_CHROME=&quot;\$CHROME_BIN&quot; NF_PORT=9420 NF_LITE_URL=http://127.0.0.1:8481/lite.html NF_FULL_URL=http://127.0.0.1:8481/index.html timeout 600 node lite_e2e.mjs 2&gt;&amp;1 | tee /tmp/nf35-lite.log
LITE_RC=\${PIPESTATUS[0]}
kill \$(cat /tmp/nf35-http.pid) 2&gt;/dev/null
echo &quot;LITE_RC=\$LITE_RC&quot;
[ &quot;\$LITE_RC&quot; = 0 ]
"

echo "--- triggering probe job ---"
code=$(curl -s -o /dev/null -w '%{http_code}' -u "builders:$TOK" -H "$CRUMB" -X POST "$J/job/nova-fox-e2e-demo35-probe/build")
echo "trigger probe -> HTTP $code"
