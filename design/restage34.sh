#!/bin/bash
# Find demo34's staged Lite bytes on the hub (sha256 prefix 7b4f00e7) and restore
# them to the awsbox staging slot that the dev loop's EE 1056 ship overwrote.
TARGET_PREFIX=7b4f00e7
FOUND=""
for d in ~/nf-env/areas ~/nf-repo/builds ~/nf-repo; do
  [ -d "$d" ] || continue
  while IFS= read -r f; do
    h=$(sha256sum "$f" 2>/dev/null | cut -c1-8)
    if [ "$h" = "$TARGET_PREFIX" ]; then FOUND="$f"; break 2; fi
  done < <(find "$d" -maxdepth 4 -name 'index.html' -size +1M 2>/dev/null | head -40)
done
if [ -z "$FOUND" ]; then echo "NOT-FOUND hub-side"; exit 1; fi
echo "FOUND: $FOUND"
sha256sum "$FOUND"
# awsbox staging currently holds the loop's EE 1056 file — show it before replacing
ssh -o BatchMode=yes wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html' 2>/dev/null || \
  ssh -o BatchMode=yes -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p" wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html'
scp -q "$FOUND" wbic16@100.78.221.38:fox-phext-launch/site/index.html && echo COPIED
ssh -o BatchMode=yes wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html' 2>/dev/null || \
  ssh -o BatchMode=yes -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p" wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html'
