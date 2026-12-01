#!/bin/bash
set +e
echo "=== CLOSE EE1429 SUPPLEMENT webroot stat (read-only) ==="
NOW=$(date +%s); echo "hub_now=$(date -Is) EE_NOW=$(( ( NOW - 1795327200 ) / 420 + 1 ))"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'date -Is; stat -c "%y %s %n" /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; ls -ld --time-style=full-iso /sites/web/fox.phext.io/assets/1427 /sites/web/fox.phext.io/assets/1405' 2>&1
echo "aws_exit=$?"
echo "=== SUPPLEMENT DONE ==="
