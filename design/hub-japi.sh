#!/bin/bash
# usage: hub-japi.sh status <n> | log <n> | trigger <TREE> <HARNESS> <PORT>
TOKEN=$(sudo cat /var/lib/jenkins/nova-fox-e2e-api-token.txt)
J=http://100.88.154.1:8080/job/nova-fox-e2e
case "$1" in
  status)
    curl -s -u "admin:$TOKEN" "$J/$2/api/json?tree=building,result,number" ;;
  log)
    curl -s -u "admin:$TOKEN" "$J/$2/consoleText" ;;
  trigger)
    curl -s -i -u "admin:$TOKEN" -X POST "$J/buildWithParameters?TREE=$2&HARNESS=$3&PORT=$4" | head -6 ;;
  queue)
    curl -s -u "admin:$TOKEN" "http://100.88.154.1:8080/queue/api/json?tree=items[task[name],why]" ;;
esac
echo
