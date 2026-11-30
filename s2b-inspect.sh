#!/bin/bash
# s2b-inspect.sh — read-only state check for the S-2b producer task.
set -u
echo "== nf-repo =="
cd ~/nf-repo || exit 1
git log --oneline -5
git status --porcelain | head -20
echo "== ls-remote exo =="
git ls-remote origin exo
echo "== builds on disk (nf-repo) =="
ls builds/ | tail -12
echo "== nf-env =="
ls ~/nf-env/
echo "== areas =="
ls ~/nf-env/areas/ 2>/dev/null
cat ~/nf-env/areas/registry* 2>/dev/null | head -40
echo "== EE now =="
python3 -c "import time; print(int((time.time()-1795327200)//420)+1)"
echo "== load =="
cat /proc/loadavg
