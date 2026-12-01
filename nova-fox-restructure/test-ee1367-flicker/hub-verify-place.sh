#!/bin/bash
set +e
echo "=== EE1367 VERIFY+PLACE START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "--- nf-flicker verify ---"
cd ~/nf-flicker || exit 1
echo "branch=$(git branch --show-current)"
echo "head=$(git rev-parse HEAD)"
echo "expected_head=22cac02b9832c3608c5ee20d4059aeb02b9f0f79"
git status --porcelain | head -30; echo "status_lines=$(git status --porcelain | wc -l)"
ls -d builds/demo74 2>&1; echo "demo74_flicker_exit=$?"
echo "--- nf-repo builds state ---"
cd ~/nf-repo || exit 1
echo "nfrepo_head=$(git rev-parse HEAD)"
echo "nfrepo_branch=$(git branch --show-current)"
ls builds/ | tail -30
if [ -d ~/nf-repo/builds/demo74 ]; then echo "demo74_in_nfrepo=PRESENT"; else echo "demo74_in_nfrepo=ABSENT"; fi
echo "--- placement ---"
if [ ! -d ~/nf-repo/builds/demo74 ]; then
  cp -a ~/nf-flicker/builds/demo74 ~/nf-repo/builds/demo74; echo "cp_exit=$?"
  echo "placed=YES_COPY"
else
  echo "placed=NO_ALREADY_PRESENT_VERIFY_ONLY"
fi
ls -d ~/nf-repo/builds/demo74 2>&1
echo "--- byte identity diff -r ---"
diff -r ~/nf-flicker/builds/demo74 ~/nf-repo/builds/demo74 > /tmp/diff1367.txt 2>&1; echo "diff_exit=$?"
wc -l /tmp/diff1367.txt; head -50 /tmp/diff1367.txt
echo "--- recursive sha256 comparison ---"
(cd ~/nf-flicker/builds/demo74 && find . -type f -print0 | sort -z | xargs -0 sha256sum) > /tmp/sha-flicker1367.txt 2>&1; echo "sha_flicker_exit=$? lines=$(wc -l < /tmp/sha-flicker1367.txt)"
(cd ~/nf-repo/builds/demo74 && find . -type f -print0 | sort -z | xargs -0 sha256sum) > /tmp/sha-nfrepo1367.txt 2>&1; echo "sha_nfrepo_exit=$? lines=$(wc -l < /tmp/sha-nfrepo1367.txt)"
diff /tmp/sha-flicker1367.txt /tmp/sha-nfrepo1367.txt > /tmp/shadiff1367.txt 2>&1; echo "sha_diff_exit=$?"
wc -l /tmp/shadiff1367.txt; head -50 /tmp/shadiff1367.txt
if [ -s /tmp/diff1367.txt ] || [ -s /tmp/shadiff1367.txt ]; then echo "BYTE_IDENTITY=DIFFER"; else echo "BYTE_IDENTITY=IDENTICAL"; fi
echo "--- nf-repo git status after placement (no commit) ---"
cd ~/nf-repo && git status --porcelain -- builds/demo74 | head -20; echo "demo74_status_lines=$(git status --porcelain -- builds/demo74 | wc -l)"
echo "=== EE1367 VERIFY+PLACE DONE ==="
