#!/bin/bash
set -u
cd ~/nf-repo || exit 1
git show 74bc378:builds/demo69/assets/1207/manifest.json | python3 -c "
import json,sys
m=json.load(sys.stdin)
def walk(d,p=''):
    if isinstance(d,dict):
        for k,v in d.items():
            if isinstance(v,(dict,list)): walk(v,p+'/'+k)
            else: print(p+'/'+k,'=',v)
walk(m)
" | tail -n 60
echo "=== raw tail of manifest ==="
git show 74bc378:builds/demo69/assets/1207/manifest.json | tail -n 80
echo "=== diff base vs skysso full ==="
diff <(git show 6931bc2:builds/demo68/assets/1207/manifest.json) <(git show 74bc378:builds/demo69/assets/1207/manifest.json)
echo "=== diff base vs stack full ==="
diff <(git show 6931bc2:builds/demo68/assets/1207/manifest.json) <(git show c166396:builds/demo69/assets/1207/manifest.json)
