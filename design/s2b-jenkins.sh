#!/bin/bash
# S-2b: create + trigger + await the Jenkins jobs for the s2bgate
# tree, via REST as the builders identity (token read from
# /root/ldap-credentials.txt, never printed). Jenkins base binds
# only to the tailnet IP. Modeled on p2fix-jenkins.sh.
set -u
BASE="http://100.88.154.1:8080"
TOKEN=$(sudo -n sed -n 's/^builders_api_token: *//p' /root/ldap-credentials.txt | tr -d ' \r')
[ -n "$TOKEN" ] || { echo "no builders token"; exit 2; }
AUTH="builders:$TOKEN"
CRUMB=$(curl -s -u "$AUTH" "$BASE/crumbIssuer/api/json" | python3 -c 'import sys,json; d=json.load(sys.stdin); print(d["crumbRequestField"]+":"+d["crumb"])' 2>/dev/null || true)

cmd="${1:-}"
case "$cmd" in
  create)
    name="${2:?}"; file="${3:?}"
    code=$(curl -s -o /dev/null -w '%{http_code}' -u "$AUTH" "$BASE/job/$name/api/json")
    if [ "$code" = "200" ]; then echo "job exists: $name"; exit 0; fi
    if [ -n "$CRUMB" ]; then
      curl -s -u "$AUTH" -H "$CRUMB" -H 'Content-Type: application/xml' \
        --data-binary @"$file" "$BASE/createItem?name=$name" -o /dev/null -w 'create %{http_code}\n'
    else
      curl -s -u "$AUTH" -H 'Content-Type: application/xml' \
        --data-binary @"$file" "$BASE/createItem?name=$name" -o /dev/null -w 'create %{http_code}\n'
    fi
    ;;
  delete)
    name="${2:?}"
    if [ -n "$CRUMB" ]; then
      curl -s -u "$AUTH" -H "$CRUMB" -X POST "$BASE/job/$name/doDelete" -o /dev/null -w 'delete %{http_code}\n'
    else
      curl -s -u "$AUTH" -X POST "$BASE/job/$name/doDelete" -o /dev/null -w 'delete %{http_code}\n'
    fi
    ;;
  trigger)
    name="${2:?}"
    if [ -n "$CRUMB" ]; then
      curl -s -u "$AUTH" -H "$CRUMB" -X POST "$BASE/job/$name/build" -o /dev/null -w 'trigger %{http_code}\n'
    else
      curl -s -u "$AUTH" -X POST "$BASE/job/$name/build" -o /dev/null -w 'trigger %{http_code}\n'
    fi
    ;;
  nextnum)
    name="${2:?}"
    curl -s -u "$AUTH" "$BASE/job/$name/api/json" | python3 -c 'import sys,json; d=json.load(sys.stdin); print(d.get("nextBuildNumber",1)-1)'
    ;;
  status)
    name="${2:?}"; num="${3:?}"
    curl -s -u "$AUTH" "$BASE/job/$name/$num/api/json" | python3 -c 'import sys,json; d=json.load(sys.stdin); print("building" if d.get("building") else d.get("result"))'
    ;;
  console)
    name="${2:?}"; num="${3:?}"
    curl -s -u "$AUTH" "$BASE/job/$name/$num/consoleText"
    ;;
  *) echo "usage: $0 create <job> <config.xml> | trigger <job> | nextnum <job> | status <job> <n> | console <job> <n>" >&2; exit 2 ;;
esac
