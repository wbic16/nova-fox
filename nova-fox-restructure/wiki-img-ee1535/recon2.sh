#!/bin/bash
# Recon 2 — page structure + image mechanism. Read-only.
set -u
W=~/nova-fox-wiki/data/wiki.phext
echo "== src/ and bin/ =="
ls -la ~/nova-fox-wiki/src/ ~/nova-fox-wiki/bin/
echo "== first 900 bytes of wiki.phext (cat -v) =="
head -c 900 "$W" | cat -v
echo
echo "== lines 1..20 =="
sed -n '1,20p' "$W" | cat -v | cut -c1-200
echo "== 'heart' occurrences (byte offsets) =="
grep -a -o -b 'heart' "$W" | head -20
echo "== tail 300 bytes (cat -v) =="
tail -c 300 "$W" | cat -v
echo
echo "== rendered shell: img tags on loopback /wiki/ =="
curl -s http://127.0.0.1:8082/wiki/ | grep -o -E '<img[^>]*>' | head
echo "== front scroll via API (1.1.1/1.1.1/1.1.1), first 1500 chars =="
curl -s "http://127.0.0.1:8082/api/scroll?name=wiki&coord=1.1.1/1.1.1/1.1.1" | head -c 1500
echo
