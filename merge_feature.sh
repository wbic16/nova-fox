#!/bin/bash
# usage: merge_feature.sh <feature_dir> <base_dir> <file...>
cd /home/wbic16/nf-repo/builds || exit 1
FEAT=$1; BASE=$2; shift 2
for f in "$@"; do
  if [ ! -e "demo24/$f" ] && [ -e "$FEAT/$f" ]; then
    cp "$FEAT/$f" "demo24/$f"; echo "NEW      $f (from $FEAT)"; continue
  fi
  if cmp -s "demo24/$f" "$BASE/$f"; then
    cp "$FEAT/$f" "demo24/$f"; echo "CLEAN    $f (ours==base, took $FEAT)"
  else
    cp "demo24/$f" /tmp/mf-ours.$$
    if git merge-file "demo24/$f" "$BASE/$f" "$FEAT/$f"; then
      echo "MERGED   $f (3-way, no conflicts)"
    else
      echo "CONFLICT $f ($?)"
    fi
  fi
done
echo '--- conflict markers in demo24 ---'
grep -l '^<<<<<<<' demo24/*.js demo24/*.mjs demo24/*.html demo24/*.py 2>/dev/null || echo none
