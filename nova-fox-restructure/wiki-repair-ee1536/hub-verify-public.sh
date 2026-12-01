#!/bin/bash
# Runs ON the hub: public-path verification of the EE 1537 wiki repair.
set -u
P=https://fox.phext.io
pass=0; fail=0
chk() { if [ "$2" = "$3" ]; then echo "PASS: $1"; pass=$((pass+1)); else echo "FAIL: $1 (want [$2] got [$3])"; fail=$((fail+1)); fi }
code() { curl -s -o /dev/null -w '%{http_code}' "$@"; }
chk "public /wiki/ 200" 200 "$(code $P/wiki/)"
chk "public /wiki/how-to-play 200" 200 "$(code $P/wiki/how-to-play)"
chk "public /wiki/the-heart-quest 200" 200 "$(code $P/wiki/the-heart-quest)"
chk "public /wiki/all 200" 200 "$(code $P/wiki/all)"
chk "public search 200" 200 "$(code "$P/wiki/search?q=gravity")"
chk "public /api/wiki/status 200" 200 "$(code $P/api/wiki/status)"
echo "== the in-game door =="
curl -s -o /dev/null -w '%{http_code} -> %{redirect_url}\n' "$P/wiki/feedback?from=game&ee=1522"
curl -sL "$P/wiki/feedback?from=game&ee=1522" > /tmp/p-door.html
chk "door lands 200" 200 "$(code -L "$P/wiki/feedback?from=game&ee=1522")"
chk "door landing shows the form" 1 "$(grep -c 'action="/wiki/feedback/submit"' /tmp/p-door.html)"
echo "== public POST reaches the instance and is refused signed-out =="
chk "public POST submit signed-out 401" 401 "$(code -X POST -d 'name=Test&note=should-not-land' $P/wiki/feedback/submit)"
echo "RESULT: pass=$pass fail=$fail"
