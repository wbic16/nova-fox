#!/bin/bash
set -u
cd ~/nf-repo || exit 1
python3 - <<'PY'
import subprocess, json, hashlib, gzip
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
def show(rev,path): return subprocess.check_output(["git","show",f"{rev}:{path}"])
def manifest_from_phext(phext):
    scrolls=explode(phext)
    gz=gzip.compress(phext,compresslevel=9,mtime=0)
    phext_sha=hashlib.sha256(phext).hexdigest()
    assets=json.loads(scrolls["1.1.1/1.1.3/1.1.1"])
    man_files=dict(assets["files"])
    man_files["nova-fox.phext"]={"bytes":len(phext),"sha256":phext_sha}
    man_files["nova-fox.phext.gz"]={"bytes":len(gz),"sha256":hashlib.sha256(gz).hexdigest()}
    nfmap=None
    for line in scrolls["1.1.1/1.1.1/1.1.1"].splitlines():
        if line.startswith("NF-MAP "): nfmap=json.loads(line[7:])
    modules=nfmap["modules"]
    lite_module="\n".join(scrolls[c] for c in modules)
    man_doc={"ee":"1207","files":man_files,
      "package":{"phextBytes":len(phext),"phextSha256":phext_sha,
        "gzBytes":len(gz),"ratio":round(len(gz)/len(phext),4),
        "moduleSha256":hashlib.sha256(lite_module.encode("utf-8")).hexdigest(),
        "shell":nfmap["shell"],"modules":modules,"moduleNames":nfmap["moduleNames"],
        "scrolls":{c:{"bytes":len(t.encode("utf-8")),"sha256":hashlib.sha256(t.encode("utf-8")).hexdigest()} for c,t in sorted(scrolls.items())}}}
    return (json.dumps(man_doc,indent=1)+"\n").encode(), gz, scrolls
for rev,d in [("6931bc2","builds/demo68"),("c166396","builds/demo69"),("74bc378","builds/demo69")]:
    phext=show(rev,f"{d}/assets/1207/nova-fox.phext")
    man,gz,scrolls=manifest_from_phext(phext)
    print(rev,"manifest match:",man==show(rev,f"{d}/assets/1207/manifest.json"),"gz match:",gz==show(rev,f"{d}/assets/1207/nova-fox.phext.gz"))
root="/home/wbic16/nf-a2-skysso/builds/demo69"
phext=open(f"{root}/assets/1207/nova-fox.phext","rb").read()
man,gz,scrolls=manifest_from_phext(phext)
open(f"{root}/assets/1207/manifest.json","wb").write(man)
open(f"{root}/assets/1207/nova-fox.phext.gz","wb").write(gz)
print("merged manifest rewritten; phext",len(phext),"gz",len(gz),"scrolls",len(scrolls))
# sanity: lite LOADER line consistency
lite=open(f"{root}/lite.html").read()
import re
m=re.search(r'const LOADER = (\{.*?\});',lite)
cfg=json.loads(m.group(1))
print("lite cfg matches merged:", cfg["packageBytes"]==len(gz) and cfg["phextBytes"]==len(phext) and cfg["phextSha256"]==hashlib.sha256(phext).hexdigest() and cfg["scrollCount"]==len(scrolls))
PY
git -C ~/nf-a2-skysso diff --stat
