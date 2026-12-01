#!/bin/bash
# Post-router verification. Loopback part runs ON awsbox; public part ON the hub.
set -u
MODE="$1"
if [ "$MODE" = "loopback" ]; then
  B=http://127.0.0.1:8082
  curl -s "$B/wiki/?from=game&ee=1522" > /tmp/door2.html
  echo "door body bytes: $(wc -c < /tmp/door2.html)"
  echo "router present: $(grep -c 'location.replace(t+location.search)' /tmp/door2.html)"
  echo "feedback mapping: $(grep -c '\"1.1.1/1.1.3/1.1.1\":\"/wiki/feedback\"' /tmp/door2.html)"
  echo "front mapping: $(grep -c '\"1.1.1/1.1.1/1.1.1\":\"/wiki/\"' /tmp/door2.html)"
  echo "how-to-play mapping: $(grep -c '\"1.1.1/1.1.13/1.1.1\":\"/wiki/how-to-play\"' /tmp/door2.html)"
  curl -s "$B/wiki/feedback" > /tmp/fb2.html
  echo "feedback page own guard: $(grep -c '1.1.1/1.1.3/1.1.1' /tmp/fb2.html) (router + guard + content refs)"
  echo "feedback form action: $(grep -c 'action=\"/wiki/feedback/submit\"' /tmp/fb2.html)"
  curl -s "$B/wiki/all" > /tmp/all2.html
  echo "index What's New (escaped): $(grep -c 'What&#39;s New' /tmp/all2.html)"
  echo "index router present: $(grep -c 'location.replace(t+location.search)' /tmp/all2.html)"
else
  P=https://fox.phext.io
  curl -s "$P/wiki/?from=game&ee=1522" > /tmp/pdoor2.html
  echo "public door body bytes: $(wc -c < /tmp/pdoor2.html)"
  echo "public router present: $(grep -c 'location.replace(t+location.search)' /tmp/pdoor2.html)"
  echo "public feedback mapping: $(grep -c '\"1.1.1/1.1.3/1.1.1\":\"/wiki/feedback\"' /tmp/pdoor2.html)"
  echo "public /wiki/how-to-play: $(curl -s -o /dev/null -w '%{http_code}' $P/wiki/how-to-play)"
  echo "public POST submit signed-out: $(curl -s -o /dev/null -w '%{http_code}' -X POST -d 'name=T&note=x' $P/wiki/feedback/submit)"
fi
