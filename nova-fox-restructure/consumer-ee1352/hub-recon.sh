#!/bin/bash
set -u
echo "=== HOST ==="; hostname; date -u; date
echo "=== REBASE-NEEDED grep ==="
grep -rn "REBASE-NEEDED" ~/nf-repo ~/nf-f12 ~/nf-flight ~/nf-portal ~/nf-portraits ~/nf-encounter ~/nf-xsurfaces ~/MR-ENTRY.md ~/*.md 2>/dev/null | head -50; echo "grep_exit=$?"
ls -d ~/nf-* 2>/dev/null
echo "=== exo ls-remote ==="
cd ~/nf-repo 2>/dev/null || { echo "NO nf-repo"; exit 2; }
git fetch origin 2>&1 | tail -5
git ls-remote origin exo 2>&1
git rev-parse origin/exo 2>&1
echo "=== local HEAD ==="; git rev-parse HEAD; git log --oneline -3
echo "=== ancestry checks (base=0cd784f5a0fea762f837b2e11f7fcfee3ded7f5d tip=f8edfcd) ==="
BASE=0cd784f5a0fea762f837b2e11f7fcfee3ded7f5d
for c in 0d3a1f8 7f7f1ec 81bce2c b556f13 b63fb54 14940eb 46cad88 fc10993 c51efdd 14ec996 f8edfcd; do
  if git cat-file -e $c^{commit} 2>/dev/null; then echo "exists $c $(git log -1 --format='%H %P %s' $c)"; else echo "MISSING $c"; fi
done
echo "--- is-ancestor chain ---"
prev=$BASE
for c in 0d3a1f8 7f7f1ec 81bce2c b556f13 b63fb54 14940eb 46cad88 fc10993 c51efdd 14ec996 f8edfcd; do
  if git merge-base --is-ancestor $prev $c; then echo "OK $prev -> $c"; else echo "FAIL $prev -> $c"; fi
  prev=$c
done
if git merge-base --is-ancestor $BASE f8edfcd; then echo "OK base ancestor of tip"; else echo "FAIL base not ancestor tip"; fi
echo "--- commits between base and tip ---"
git log --oneline $BASE..f8edfcd 2>&1
echo "=== Jenkins recon ==="
ls -la ~/hub-japi.sh /root/hub-japi.sh ./hub-japi.sh 2>/dev/null; find ~ -maxdepth 3 -name "hub-japi.sh" 2>/dev/null | head
find / -maxdepth 4 -name "hub-japi.sh" 2>/dev/null | head
ps aux | grep -i -E "jenkins|cdp_test|nova-fox-e2e" | grep -v grep | head -20
echo "--- jenkins home guess ---"
ls /var/lib/jenkins/jobs/ 2>/dev/null | head; ls ~/jenkins/jobs/ 2>/dev/null | head; find / -maxdepth 6 -type d -name "nova-fox-e2e" 2>/dev/null | head
