#!/bin/bash
# Runs ON awsbox: loopback verification of the front-page image swap.
set -u
chmod 600 ~/nova-fox-wiki/data/wiki.phext
B=http://127.0.0.1:8082
echo "== status =="
curl -s $B/api/wiki/status; echo
echo "== front scroll checks =="
curl -s "$B/api/scroll?name=wiki&coord=1.1.1/1.1.1/1.1.1" > /tmp/front-ee1535.json
grep -c "A world is broken. You are the fox." /tmp/front-ee1535.json
grep -o "nova-fox-front.webp" /tmp/front-ee1535.json | head -1
echo "image.jpg occurrences (want 0):"; grep -o "image\.jpg" /tmp/front-ee1535.json | wc -l
echo "exo-dreams occurrences (want 0):"; grep -o "exo-dreams" /tmp/front-ee1535.json | wc -l
echo "old heart alt occurrences (want 0):"; grep -o "braided light, from exo-dreams" /tmp/front-ee1535.json | wc -l
echo "== shell img tags =="
curl -s $B/wiki/ | grep -o -E '<img[^>]*>'
echo "== media slot 1 (replacement) =="
curl -s -D /tmp/m1.hdr -o /tmp/m1.bin "$B/api/wiki/media/9.9.9/9.9.9/1.1.1"
grep -i -E "HTTP/|content-type|content-length" /tmp/m1.hdr
ls -la /tmp/m1.bin; sha256sum /tmp/m1.bin
head -c 12 /tmp/m1.bin | xxd | head -1
echo "== media slot 2 (cover, must be untouched) =="
curl -s -o /tmp/m2.bin "$B/api/wiki/media/9.9.9/9.9.9/1.1.2"
ls -la /tmp/m2.bin; sha256sum /tmp/m2.bin
echo "== feedback scroll still fine =="
curl -s "$B/api/scroll?name=wiki&coord=1.1.1/1.1.3/1.1.1" | head -c 120; echo
