#!/bin/bash
set -e
A=~/nf-env/areas/demo33
cp ~/probe-1034.mjs $A/engine/integration/probe-1034.mjs
cp ~/probe-1034.mjs $A/builds/demo34/probe-1034.mjs
cp ~/probe-1034.mjs ~/nf-repo/builds/demo34/probe-1034.mjs
TOKEN=$(sudo sed -n 's/^builders_api_token:[[:space:]]*//p' /root/ldap-credentials.txt | head -1 | tr -d '\r')
[ -n "$TOKEN" ] || { echo TOKEN_EMPTY; exit 2; }
BASE=http://100.88.154.1:8080
CRUMB=$(curl -s -u "builders:$TOKEN" "$BASE/crumbIssuer/api/json" | sed -n 's/.*"crumb":"\([^"]*\)".*/\1/p')
echo "crumb: $([ -n "$CRUMB" ] && echo yes || echo none)"
mkjob() {
  local name=$1 src=$2; shift 2
  sed "$@" ~/demo34-jcfg/$src.xml > /tmp/$name.xml
  local code
  code=$(curl -s -o /tmp/$name.out -w '%{http_code}' -u "builders:$TOKEN" \
    -H "Jenkins-Crumb: $CRUMB" -H 'Content-Type: application/xml' \
    --data-binary @/tmp/$name.xml -X POST "$BASE/createItem?name=$name")
  echo "$name -> $code"
  if [ "$code" = "400" ]; then
    # already exists: reconfigure instead
    code=$(curl -s -o /tmp/$name.out -w '%{http_code}' -u "builders:$TOKEN" \
      -H "Jenkins-Crumb: $CRUMB" -H 'Content-Type: application/xml' \
      --data-binary @/tmp/$name.xml -X POST "$BASE/job/$name/config.xml")
    echo "$name reconfigure -> $code"
  fi
}
mkjob nova-fox-e2e-demo34-probe nova-fox-e2e-demo31-probe \
  -e 's/demo31/demo34/g' -e 's/probe-1023/probe-1034/g' -e 's/NF_PORT=9412/NF_PORT=9416/'
mkjob nova-fox-e2e-demo34 nova-fox-e2e-demo31 \
  -e 's/demo31/demo34/g' -e 's/NF_PORT=9414/NF_PORT=9417/'
mkjob nova-fox-e2e-demo34-lite nova-fox-e2e-demo30-lite \
  -e 's/nf30-repo/nf-repo/g' -e 's/demo30/demo34/g' -e 's/8477/8479/g' \
  -e 's/NF_PORT=9411/NF_PORT=9418/' -e 's/nf30-http/nf34-http/g' -e 's/nf30-lite2/nf34-lite/g'
for j in nova-fox-e2e-demo34-probe nova-fox-e2e-demo34 nova-fox-e2e-demo34-lite; do
  curl -s -u "builders:$TOKEN" "$BASE/job/$j/api/json?tree=name" | head -c 120; echo " <- $j"
done
