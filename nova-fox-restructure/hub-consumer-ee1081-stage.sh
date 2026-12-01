#!/bin/bash
# Consumer staging for demo41 — run ONLY after unit + Jenkins gates are green.
# Faithful Lite discipline: if the current EE differs from the build EE (1081),
# rebuild hub-side with NF_EE=<current EE> so the stamped token and the
# assets/<EE>/ directory agree (demo40 precedent: token EE == assets dir EE),
# commit that restamp as its own commit and push (never force). Then stage
# lite.html as the slot's index.html + assets/<EE>/ to awsbox via the hub ssh
# route, and verify sha256 at both ends AFTER stamping. Webroot untouched.
set -eu
cd /home/wbic16/nf-repo
BUILD_EE=1081
EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))
echo "EE_AT_STAGING=$EE_NOW BUILD_EE=$BUILD_EE"
git fetch origin exo
echo "HEAD=$(git rev-parse HEAD) origin=$(git rev-parse origin/exo)"
[ "$(git rev-parse HEAD)" = "$(git rev-parse origin/exo)" ] || { echo "HEAD NOT AT ORIGIN — STOP"; exit 3; }
SHIP_EE=$EE_NOW
if [ "$EE_NOW" != "$BUILD_EE" ]; then
  echo "=== RESTAMP REBUILD at EE $EE_NOW ==="
  python3 - "$EE_NOW" <<'PY'
import re, sys, pathlib
ee = sys.argv[1]
p = pathlib.Path("builds/demo41/game3.js")
t = p.read_text(encoding="utf-8")
t2, n = re.subn(r'NF_SHIP_EE:\d+', f'NF_SHIP_EE:{ee}', t)
assert n == 1, f"token replacements={n}"
p.write_text(t2, encoding="utf-8")
print("game3 token restamped to", ee)
PY
  (cd builds/demo41 && NF_EE=$EE_NOW python3 build3.py --lite > /tmp/demo41-restamp-build.log 2>&1; echo "restamp_build_exit=$?")
  cat /tmp/demo41-restamp-build.log
  (cd builds/demo41 && node test3.mjs > /tmp/demo41-unit-restamp.log 2>&1; echo "unit_restamp_exit=$?")
  tail -2 /tmp/demo41-unit-restamp.log
  grep -q ' 0 failed' /tmp/demo41-unit-restamp.log || { echo "RESTAMP UNIT NOT GREEN — STOP, stage nothing"; exit 5; }
  git add builds/demo41
  git -c user.name="Emise (consumer)" -c user.email="emise@phext.io" commit -m "demo41: restamp NF_SHIP_EE to $EE_NOW at staging (consumer)" > /tmp/demo41-restamp-commit.log 2>&1; echo "restamp_commit_exit=$?"
  tail -2 /tmp/demo41-restamp-commit.log
  git push origin exo 2>&1 | tail -3
  git fetch origin exo
  [ "$(git rev-parse HEAD)" = "$(git rev-parse origin/exo)" ] && echo "RESTAMP PUSH VERIFIED" || { echo "RESTAMP PUSH FAILED — STOP"; exit 6; }
fi
echo "SHIP_EE=$SHIP_EE HEAD=$(git rev-parse HEAD)"
echo "=== PRE-STAGE VERIFY (hub) ==="
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo41/lite.html | sort | uniq -c
echo "lite_token_count=$(grep -o "NF_SHIP_EE:$SHIP_EE" builds/demo41/lite.html | wc -l)"
ls builds/demo41/assets/$SHIP_EE | wc -l
sha256sum builds/demo41/lite.html | tee /tmp/demo41-staged-sha.txt
HUB_SHA=$(sha256sum builds/demo41/lite.html | awk '{print $1}')
echo "HUB_LITE_SHA=$HUB_SHA"
echo "=== STAGE to awsbox via hub route ==="
ssh -o StrictHostKeyChecking=accept-new -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 'echo SLOT_BEFORE; sha256sum ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/'
scp -o BatchMode=yes -o ConnectTimeout=20 builds/demo41/lite.html wbic16@100.78.221.38:/home/wbic16/fox-phext-launch/site/index.html.new
ssh -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 "mkdir -p ~/fox-phext-launch/site/assets/$SHIP_EE"
scp -o BatchMode=yes -o ConnectTimeout=30 -r builds/demo41/assets/$SHIP_EE/. wbic16@100.78.221.38:/home/wbic16/fox-phext-launch/site/assets/$SHIP_EE/
ssh -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 'mv ~/fox-phext-launch/site/index.html.new ~/fox-phext-launch/site/index.html; echo SLOT_AFTER; sha256sum ~/fox-phext-launch/site/index.html; stat -c "%s" ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/$SHIP_EE_PLACEHOLDER 2>/dev/null; echo WEBROOT; sha256sum /sites/web/fox.phext.io/index.html; grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/index.html | sort | uniq -c' 
echo "=== POST-STAGE VERIFY ==="
ssh -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 "sha256sum ~/fox-phext-launch/site/index.html; ls ~/fox-phext-launch/site/assets/$SHIP_EE | wc -l; ls ~/fox-phext-launch/site/assets/$SHIP_EE | head -5; cat ~/fox-phext-launch/site/assets/$SHIP_EE/manifest.json | head -3"
echo "expected_hub_sha=$HUB_SHA ship_ee=$SHIP_EE"
echo "=== DONE STAGE ==="
