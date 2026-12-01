#!/bin/bash
set +e
echo "=== CONSUMER EE1703 LAND variants-trim -> demo162 ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -2
HEAD=$(git rev-parse origin/exo); echo "origin_exo=$HEAD"
if [ "$HEAD" != "db9dbb07873d583ca00f0e2902de683d29b43ae6" ]; then echo "STOP_HEAD_MOVED"; exit 2; fi
# verify trim delta vs demo160 inside trim worktree (file-level)
echo "--- trim tree diff demo160 vs demo161 (excluding assets snapshots) ---"
diff -rq ~/nf-trim-ee1697/builds/demo160 ~/nf-trim-ee1697/builds/demo161 2>/dev/null | grep -v "assets/1" | head -30
# consumer worktree
WT=~/nf-consumer-ee1703
if [ -d "$WT" ]; then git worktree remove --force "$WT" 2>&1; git branch -D ee1703-consumer 2>&1; fi
git worktree add -b ee1703-consumer "$WT" db9dbb07873d583ca00f0e2902de683d29b43ae6 2>&1; echo "wt_exit=$?"
cd "$WT" || exit 1
echo "head=$(git rev-parse HEAD) status=$(git status --porcelain | wc -l)"
# copy demo160 -> demo162 via repo copy-tree.sh
cat copy-tree.sh | head -20
bash copy-tree.sh builds/demo160 builds/demo162 > /tmp/c1703-copy.log 2>&1; echo "copy_exit=$?"; cat /tmp/c1703-copy.log | tail -5
ls builds/demo162 | head; echo "demo162_NF:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo162/index.html | sort | uniq -c
# land delta: direct copies for stamp-untouched files
for f in regen-variants.py variants-registry.json test3.mjs; do cp ~/nf-trim-ee1697/builds/demo161/$f builds/demo162/$f; echo "copied $f $(sha256sum builds/demo162/$f)"; done
# page3.html: three-way merge (current=stamped demo162, base=f2 demo160, other=trim demo161)
mkdir -p /tmp/c1703-3way
git show f2c3285284351088af06b7a8952410ea4abfa7bd:builds/demo160/page3.html > /tmp/c1703-3way/page3-base.html
cp builds/demo162/page3.html /tmp/c1703-3way/page3-current.html
cp ~/nf-trim-ee1697/builds/demo161/page3.html /tmp/c1703-3way/page3-other.html
git merge-file /tmp/c1703-3way/page3-current.html /tmp/c1703-3way/page3-base.html /tmp/c1703-3way/page3-other.html; echo "merge_file_exit=$?"
if grep -q "<<<<<<<" /tmp/c1703-3way/page3-current.html; then echo "CONFLICT page3.html"; grep -n "<<<<<<<\|=======\|>>>>>>>" /tmp/c1703-3way/page3-current.html | head; exit 3; fi
cp /tmp/c1703-3way/page3-current.html builds/demo162/page3.html
echo "page3_merged_sha=$(sha256sum builds/demo162/page3.html)"
echo "page3_NF_in_source:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo162/page3.html | sort | uniq -c; grep -o "Nova Fox (EE[0-9]*)" builds/demo162/page3.html | head -2
# verify other delta expectations before build
echo "game3_vs_demo160:"; diff -q builds/demo160/game3.js builds/demo162/game3.js && echo IDENTICAL
echo "built_module_vs_demo160:"; diff -q builds/demo160/_built_module3.mjs builds/demo162/_built_module3.mjs && echo IDENTICAL
# rebuild built outputs
cd builds/demo162 || exit 1
grep -n "sys.argv\|--lite" build3.py | head -10
python3 build3.py > /tmp/c1703-build.log 2>&1; echo "build_exit=$?"; tail -4 /tmp/c1703-build.log
python3 build3.py --lite > /tmp/c1703-build-lite.log 2>&1; echo "build_lite_exit=$?"; tail -4 /tmp/c1703-build-lite.log
sha256sum index.html lite.html
echo "index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
echo "title:"; grep -o "<title>[^<]*</title>" index.html | head -1
cd "$WT"
echo "--- demo162 vs demo160 diff (whole tree, excl assets snapshots) ---"
diff -rq builds/demo160 builds/demo162 2>/dev/null | grep -v "assets/1" | head -30
echo "--- archive integrity after regen/build ---"
sha256sum ~/nf-variants/manifest.json ~/nf-variants/fragments.json; ls ~/nf-variants/ | grep -E '^[0-9]+$' | wc -l
python3 builds/demo162/regen-variants.py --verify-only 2>&1 | tail -3 || true
echo "--- unit ---"
cd builds/demo162 && node test3.mjs > /tmp/c1703-unit.log 2>&1; echo "unit_exit=$?"; grep -E "passed|failed" /tmp/c1703-unit.log | tail -3
cd "$WT"; echo "status:"; git status --porcelain | grep -v "assets/" | head -20; echo "status_count_all=$(git status --porcelain | wc -l)"
echo "=== LAND DONE (no commit yet) ==="
