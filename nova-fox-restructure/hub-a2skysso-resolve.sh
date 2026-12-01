#!/bin/bash
set -u
cd ~/nf-repo || exit 1
python3 - <<'PY'
import subprocess, json, hashlib, gzip, re, sys
from collections import Counter

LEVELS=[0x01,0x1F,0x1E,0x1D,0x1C,0x1A,0x19,0x18,0x17]
def explode(data):
    levels={b:i for i,b in enumerate(LEVELS)}
    coord=[1]*9; scrolls={}; start=0
    def key(): return f"{coord[0]}.{coord[1]}.{coord[2]}/{coord[3]}.{coord[4]}.{coord[5]}/{coord[6]}.{coord[7]}.{coord[8]}"
    for i,b in enumerate(data):
        if b in levels:
            scrolls[key()]=data[start:i].decode("utf-8")
            lvl=levels[b]; coord[lvl]+=1
            for j in range(lvl+1,9): coord[j]=1
            start=i+1
    scrolls[key()]=data[start:].decode("utf-8")
    return scrolls

def show(rev,path):
    return subprocess.check_output(["git","show",f"{rev}:{path}"])

def manifest_from_phext(phext_bytes):
    scrolls=explode(phext_bytes)
    gz=gzip.compress(phext_bytes,compresslevel=9,mtime=0)
    phext_sha=hashlib.sha256(phext_bytes).hexdigest()
    assets=json.loads(scrolls["1.1.1/1.1.3/1.1.1"])
    man_files=dict(assets["files"])
    man_files["nova-fox.phext"]={"bytes":len(phext_bytes),"sha256":phext_sha}
    man_files["nova-fox.phext.gz"]={"bytes":len(gz),"sha256":hashlib.sha256(gz).hexdigest()}
    nfmap=None
    for line in scrolls["1.1.1/1.1.1/1.1.1"].splitlines():
        if line.startswith("NF-MAP "): nfmap=json.loads(line[7:])
    modules=nfmap["modules"]
    lite_module="\n".join(scrolls[c] for c in modules)
    man_doc={"ee":"1207","files":man_files,
      "package":{"phextBytes":len(phext_bytes),"phextSha256":phext_sha,
        "gzBytes":len(gz),"ratio":round(len(gz)/len(phext_bytes),4),
        "moduleSha256":hashlib.sha256(lite_module.encode("utf-8")).hexdigest(),
        "shell":nfmap["shell"],"modules":modules,"moduleNames":nfmap["moduleNames"],
        "scrolls":{c:{"bytes":len(t.encode("utf-8")),"sha256":hashlib.sha256(t.encode("utf-8")).hexdigest()} for c,t in sorted(scrolls.items(), key=lambda kv: tuple(int(x) for x in kv[0].replace("/",".").split(".")))}}}
    return (json.dumps(man_doc,indent=1)+"\n").encode(), gz, scrolls

print("=== REPRODUCTION CHECK (method must rebuild each version's manifest+gz byte-identically) ===")
for rev,d in [("6931bc2","builds/demo68"),("c166396","builds/demo69"),("74bc378","builds/demo69")]:
    phext=show(rev,f"{d}/assets/1207/nova-fox.phext")
    man,gz,scrolls=manifest_from_phext(phext)
    orig_man=show(rev,f"{d}/assets/1207/manifest.json")
    orig_gz=show(rev,f"{d}/assets/1207/nova-fox.phext.gz")
    print(rev, "manifest match:", man==orig_man, "gz match:", gz==orig_gz, "scrolls:", len(scrolls))

# ---- resolve test3.mjs conflict: ours blocks then theirs block ----
p="/home/wbic16/nf-a2-skysso/builds/demo69/test3.mjs"
t=open(p).read()
assert t.count("<<<<<<<")==1
pre,rest=t.split("<<<<<<< /tmp/sky3/ours\n",1)
ours,rest=rest.split("||||||| /tmp/sky3/base\n",1)
_base,rest=rest.split("=======\n",1)
theirs,post=rest.split(">>>>>>> /tmp/sky3/theirs\n",1)
resolved=pre+ours+theirs+post
open(p,"w").write(resolved)
print("test3 resolved: markers left:", resolved.count("<<<<<<<"), "check() calls:", resolved.count("check("))

# ---- merged phext -> gz + manifest + lite LOADER ----
root="/home/wbic16/nf-a2-skysso/builds/demo69"
phext=open(f"{root}/assets/1207/nova-fox.phext","rb").read()
man,gz,scrolls=manifest_from_phext(phext)
open(f"{root}/assets/1207/nova-fox.phext.gz","wb").write(gz)
open(f"{root}/assets/1207/manifest.json","wb").write(man)
print("merged: phext bytes",len(phext),"gz bytes",len(gz),"scrolls",len(scrolls),"moduleSha",json.loads(man)["package"]["moduleSha256"])

# lite.html conflict resolution
lp=f"{root}/lite.html"
lt=open(lp).read()
assert lt.count("<<<<<<<")==1, lt.count("<<<<<<<")
pre,rest=lt.split("<<<<<<< /tmp/sky3/ours\n",1)
ours,rest=rest.split("||||||| /tmp/sky3/base\n",1)
_base,rest=rest.split("=======\n",1)
_theirs,post=rest.split(">>>>>>> /tmp/sky3/theirs\n",1)
ours_lines=[l for l in ours.splitlines() if "LOADER = " not in l]
loader_cfg={"ee":"1207","packageUrl":"assets/1207/nova-fox.phext.gz","packageBytes":len(gz),"phextBytes":len(phext),"phextSha256":hashlib.sha256(phext).hexdigest(),"scrollCount":len(scrolls),"fullUrl":"index.html"}
loader_line="const LOADER = "+json.dumps(loader_cfg)+";"
new=pre+"\n".join(ours_lines)+"\n"+loader_line+"\n"+post
open(lp,"w").write(new)
print("lite resolved: markers left:", new.count("<<<<<<<"))
print("lite ours kept lines:", ours_lines)
PY
echo "=== markers anywhere? ==="
grep -rn '^<<<<<<<\|^>>>>>>>' ~/nf-a2-skysso/builds/demo69 --include='*.js' --include='*.mjs' --include='*.html' --include='*.json' -l | grep -v assets/ || echo "none in sources"
grep -c '^<<<<<<<' ~/nf-a2-skysso/builds/demo69/assets/1207/nova-fox.phext ~/nf-a2-skysso/builds/demo69/assets/1207/manifest.json ~/nf-a2-skysso/builds/demo69/_built_module3.mjs || true
echo "=== status ==="
git -C ~/nf-a2-skysso status --porcelain
git -C ~/nf-a2-skysso diff --stat
node --check ~/nf-a2-skysso/builds/demo69/test3.mjs && echo "test3 syntax OK"
