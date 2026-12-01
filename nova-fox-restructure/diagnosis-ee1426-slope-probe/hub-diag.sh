#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== HEAD ==="
git log --oneline -3
echo "=== console files present ==="
ls -la /tmp/e2e78-console.txt /tmp/e2e77-console.txt /tmp/e2e75-console.txt /tmp/nf1419-console.txt /tmp/e2e76-console.txt 2>&1
TOKEN=$(grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
if [ -z "$TOKEN" ]; then TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//'); fi
echo "TOKEN_LEN:${#TOKEN}"
for bn in 75 76 77 78; do
  f=/tmp/e2e${bn}-console-diag1426.txt
  curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$bn/consoleText" > "$f"
  echo "build $bn fetched_lines:"; wc -l "$f"
done
echo "=== use canonical files if present else fetched ==="
for bn in 75 76 77 78; do
  case $bn in
    75) src=/tmp/e2e75-console.txt ;;
    76) src=/tmp/nf1419-console.txt ;;
    77) src=/tmp/e2e77-console.txt ;;
    78) src=/tmp/e2e78-console.txt ;;
  esac
  if [ ! -s "$src" ]; then src=/tmp/e2e${bn}-console-diag1426.txt; fi
  echo "--- build $bn src=$src ---"
  grep -n -i "slope probe\|slope\|carve\|E2E-SUMMARY" "$src" | head -60
done
echo "=== #78 console lines 220-260 ==="
sed -n '220,260p' /tmp/e2e78-console.txt 2>/dev/null || sed -n '220,260p' /tmp/e2e78-console-diag1426.txt
echo "=== #78 all FAIL / console errors ==="
grep -n "FAIL\|console error\|CONSOLE\|pageerror\|Error" /tmp/e2e78-console.txt 2>/dev/null | head -80
echo "=== Jenkins api 75-78 ==="
for bn in 75 76 77 78; do
  curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$bn/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('build',d.get('number'),'result',d.get('result'),'duration_ms',d.get('duration'))" 2>/dev/null || echo "build $bn api parse fail"
done
echo "DIAG_DONE"
