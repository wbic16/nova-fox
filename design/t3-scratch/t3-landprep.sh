set -eu
cd ~/nf-repo
git fetch origin exo 2>&1 | tail -1
echo "exo head: $(git rev-parse origin/exo)"
git ls-tree --name-only origin/exo builds/ | tail -8
echo "--- demo57 dir on disk (area) ---"
ls ~/nf-env/areas/t3lite/builds/demo57 | head -60
echo "--- stray check ---"
ls ~/nf-env/areas/t3lite/builds/demo57 | grep -i "probe\|diag\|bisect\|write\|self" || true
echo "--- demo55 tracked files ---"
git ls-tree --name-only origin/exo builds/demo55/ | sed 's|builds/demo55/||' | head -60
