#!/bin/bash
# P-2 fix: create + trigger + await the two Jenkins jobs for the
# fixed tree, via REST as the builders identity (token read from
# /root/ldap-credentials.txt, never printed). Jenkins base binds
# only to the tailnet IP.
set -u
BASE="http://100.88.154.1:8080"
TOKEN=$(sudo -n grep -E '^builders_api_token:' /root/ldap-credentials.txt | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
[ -n "$TOKEN" ] || { echo "no builders token"; exit 2; }
AUTH="builders:$TOKEN"
CRUMB=$(curl -s -u "$AUTH" "$BASE/crumbIssuer/api/json" | python3 -c 'import sys,json; d=json.load(sys.stdin); print(d["crumbRequestField"]+":"+d["crumb"])' 2>/dev/null || true)

api() { # method path [data-file]
  if [ -n "$CRUMB" ]; then
    curl -s -u "$AUTH" -H "$CRUMB" -X "$1" ${3:+--data-binary @"$3"} "$BASE$2"
  else
    curl -s -u "$AUTH" -X "$1" ${3:+--data-binary @"$3"} "$BASE$2"
  fi
}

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
  trigger)
    name="${2:?}"
    loc=$(api POST "/job/$name/build" | true)
    # queue item: poll the queue for our item is overkill; the build
    # number appears as nextBuildNumber-1 once scheduled.
    echo "triggered $name"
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
