#!/bin/bash
set -u
cd ~/nf-repo || exit 1
mkdir -p /tmp/skygen
for revpath in "6931bc2:builds/demo68" "c166396:builds/demo69" "74bc378:builds/demo69"; do
  rev="${revpath%%:*}"; dir="${revpath##*:}"
  git show "$rev:$dir/assets/1207/nova-fox.phext" > "/tmp/skygen/$rev.phext"
  git show "$rev:$dir/assets/1207/nova-fox.phext.gz" > "/tmp/skygen/$rev.gz"
  echo "--- $rev gunzip==phext?"
  gunzip -c "/tmp/skygen/$rev.gz" | cmp - "/tmp/skygen/$rev.phext" && echo SAME || echo DIFFER
  echo "--- $rev python gzip mtime0 lvl9 recompress cmp"
  python3 -c "
import gzip,sys
data=open('/tmp/skygen/$rev.phext','rb').read()
out=gzip.compress(data,compresslevel=9,mtime=0)
orig=open('/tmp/skygen/$rev.gz','rb').read()
print('recompressed==orig:', out==orig, len(out), len(orig))
"
done
echo "=== manifest top-level keys ==="
git show 74bc378:builds/demo69/assets/1207/manifest.json | python3 -c "
import json,sys
m=json.load(sys.stdin)
def walk(d,p=''):
    if isinstance(d,dict):
        for k,v in d.items():
            if isinstance(v,(dict,list)): walk(v,p+'/'+k)
            else: print(p+'/'+k,'=',v)
walk(m)
" | head -n 80
echo "=== manifest diff stack vs skysso (line count) ==="
diff <(git show c166396:builds/demo69/assets/1207/manifest.json) <(git show 74bc378:builds/demo69/assets/1207/manifest.json) | wc -l
