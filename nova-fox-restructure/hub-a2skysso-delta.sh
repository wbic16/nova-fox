#!/bin/bash
set -u
cd ~/nf-repo || exit 1
python3 - <<'PY'
import subprocess
def ls(rev, prefix):
    out=subprocess.check_output(["git","ls-tree","-r",rev,"--",prefix]).decode()
    d={}
    for line in out.splitlines():
        meta,path=line.split("\t")
        d[path]=meta.split()[2]
    return d
base=ls("6931bc2","builds/demo68")
stack=ls("c166396","builds/demo69")
orig=ls("74bc378","builds/demo69")
files=["_built_module3.mjs","assets/1207/manifest.json","assets/1207/nova-fox.phext","assets/1207/nova-fox.phext.gz","economy.js","game3.js","index.html","lite.html","page3.html","test3.mjs","world.js"]
for rel in files:
    b=base.get("builds/demo68/"+rel)
    s=stack.get("builds/demo69/"+rel)
    o=orig.get("builds/demo69/"+rel)
    print(f"{rel}: base==stack:{b==s} base==skysso:{b==o} stack==skysso:{s==o}")
    print(f"  base={b} stack={s} skysso={o}")
print("--- stack delta vs base (all files) ---")
cnt=0
for p,h in sorted(stack.items()):
    rel=p[len("builds/demo69/"):]
    bp="builds/demo68/"+rel
    if base.get(bp)!=h:
        print(" ",rel); cnt+=1
print("stack diff count",cnt)
PY
echo "=== sizes assets ==="
git cat-file -s 6931bc2:builds/demo68/assets/1207/nova-fox.phext
git cat-file -s c166396:builds/demo69/assets/1207/nova-fox.phext
git cat-file -s 74bc378:builds/demo69/assets/1207/nova-fox.phext
git cat-file -s 6931bc2:builds/demo68/assets/1207/nova-fox.phext.gz
git cat-file -s c166396:builds/demo69/assets/1207/nova-fox.phext.gz
git cat-file -s 74bc378:builds/demo69/assets/1207/nova-fox.phext.gz
echo "=== manifest diff base vs skysso ==="
diff <(git show 6931bc2:builds/demo68/assets/1207/manifest.json) <(git show 74bc378:builds/demo69/assets/1207/manifest.json) | head -n 50
echo "=== manifest diff base vs stack ==="
diff <(git show 6931bc2:builds/demo68/assets/1207/manifest.json) <(git show c166396:builds/demo69/assets/1207/manifest.json) | head -n 50
echo "=== phext diff base vs skysso stat ==="
diff <(git show 6931bc2:builds/demo68/assets/1207/nova-fox.phext) <(git show 74bc378:builds/demo69/assets/1207/nova-fox.phext) | head -n 80
echo "=== phext diff base vs stack stat ==="
diff <(git show 6931bc2:builds/demo68/assets/1207/nova-fox.phext) <(git show c166396:builds/demo69/assets/1207/nova-fox.phext) | wc -l
diff <(git show 6931bc2:builds/demo68/assets/1207/nova-fox.phext) <(git show 74bc378:builds/demo69/assets/1207/nova-fox.phext) | wc -l
