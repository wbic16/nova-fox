#!/bin/bash
set +e
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
STAMP=db9dbb07873d583ca00f0e2902de683d29b43ae6
echo "=== files in demo160 at stamp containing captain markers ==="
git ls-tree -r --name-only $STAMP builds/demo160 | head -80
for f in $(git ls-tree -r --name-only $STAMP builds/demo160 | grep -E '\.(js|mjs|html)$'); do
  git show ${STAMP}:$f > /tmp/cv2_tmp 2>/dev/null
  for m in CAPTAIN_LIMP_PEG_FACTOR CAPTAIN_STILL_MS CAPTAIN_HEAD_LAG_MS captainNoteHz; do
    c=$(grep -o "$m" /tmp/cv2_tmp | wc -l)
    if [ "$c" != "0" ]; then echo "$f $m count:$c"; grep -n "$m" /tmp/cv2_tmp | head -3; fi
  done
done
echo "=== world.js specific ==="
git show ${STAMP}:builds/demo160/world.js > /tmp/close1702_world_js 2>&1; echo "exit:$? bytes:$(wc -c < /tmp/close1702_world_js)"
sha256sum /tmp/close1702_world_js
for m in CAPTAIN_LIMP_PEG_FACTOR CAPTAIN_STILL_MS CAPTAIN_HEAD_LAG_MS captainNoteHz CAPTAIN; do echo "world.js $m count: $(grep -o "$m" /tmp/close1702_world_js | wc -l)"; done
grep -n 'CAPTAIN_LIMP_PEG_FACTOR\|CAPTAIN_STILL_MS\|CAPTAIN_HEAD_LAG_MS\|captainNoteHz' /tmp/close1702_world_js | head -20
echo "=== game3 values search broader ==="
git show ${STAMP}:builds/demo160/game3.js > /tmp/close1702_game3_js
grep -n 'LIMP\|STILL_MS\|HEAD_LAG\|0\.62\|3000\|500' /tmp/close1702_game3_js | grep -i captain | head -20
echo "=== awsbox cover location ==="
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'bash -s' <<'AWS'
set +e
cd ~/fox-phext-launch/site || exit 1
echo "site ls:"; ls -l
echo "assets ls cover:"; ls -l assets/cover.jpg assets/1702/*.jpg 2>&1; find . -maxdepth 3 -name 'cover.jpg' -exec sha256sum {} \; -exec ls -l {} \;
echo "expected cover: 4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb"
AWS
echo "aws_exit:$?"
