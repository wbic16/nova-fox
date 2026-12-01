#!/bin/bash
# jk-p3.sh — Jenkins REST helper for the P-3 jobs (builders identity).
# The API token is read from the root-only credentials file at run
# time and never printed or copied. Usage:
#   jk-p3.sh create <job> <config.xml>
#   jk-p3.sh build <job>
#   jk-p3.sh status <job>
#   jk-p3.sh console <job>
set -u
BASE="http://100.88.154.1:8080"
TOKEN=$(sudo awk -F': *' '$1=="builders_api_token" {print $2}' /root/ldap-credentials.txt)
[ -n "$TOKEN" ] || { echo "no builders token"; exit 2; }
AUTH="builders:$TOKEN"
crumb() {
  curl -s -u "$AUTH" "$BASE/crumbIssuer/api/json" |
    python3 -c 'import json,sys; d=json.load(sys.stdin); print(d["crumbRequestField"]+":"+d["crumb"])' 2>/dev/null
}
cmd="${1:?}"; job="${2:?}"
case "$cmd" in
  create)
    cfg="${3:?config xml required}"
    code=$(curl -s -o /dev/null -w "%{http_code}" -u "$AUTH" "$BASE/job/$job/api/json")
    if [ "$code" = "200" ]; then echo "exists: $job"; exit 0; fi
    CR=$(crumb)
    curl -s -u "$AUTH" -H "$CR" -H "Content-Type: application/xml" \
      --data-binary "@$cfg" "$BASE/createItem?name=$job" -o /dev/null -w "create $job -> %{http_code}\n"
    ;;
  build)
    CR=$(crumb)
    curl -s -u "$AUTH" -H "$CR" -X POST "$BASE/job/$job/build" -o /dev/null -w "build $job -> %{http_code}\n"
    ;;
  status)
    curl -s -u "$AUTH" "$BASE/job/$job/lastBuild/api/json" |
      python3 -c 'import json,sys; d=json.load(sys.stdin); print("number:", d.get("number"), "building:", d.get("building"), "result:", d.get("result"))'
    ;;
  console)
    curl -s -u "$AUTH" "$BASE/job/$job/lastBuild/consoleText" | tail -n "${TAIL:-40}"
    ;;
  *) echo "usage: create|build|status|console" >&2; exit 2 ;;
esac
