import gzip, json, re
data = gzip.decompress(open("/home/wbic16/nf-env/areas/t3lite/builds/demo57/assets/1081/nova-fox.phext.gz","rb").read())
LEVELS = [0x01,0x1F,0x1E,0x1D,0x1C,0x1A,0x19,0x18,0x17]
lvl = {b:i for i,b in enumerate(LEVELS)}
coord=[1]*9; scrolls={}; start=0
def key(): return f"{coord[0]}.{coord[1]}.{coord[2]}/{coord[3]}.{coord[4]}.{coord[5]}/{coord[6]}.{coord[7]}.{coord[8]}"
for i,b in enumerate(data):
    if b in lvl:
        scrolls[key()]=data[start:i]; l=lvl[b]; coord[l]+=1
        for j in range(l+1,9): coord[j]=1
        start=i+1
scrolls[key()]=data[start:]
home = scrolls["1.1.1/1.1.1/1.1.1"].decode()
mapj = json.loads([l for l in home.split("\n") if l.startswith("NF-MAP ")][0][7:])
module = "\n".join(scrolls[c].decode() for c in mapj["modules"])
for pat in ["</script", "<script", "<!--", "-->", "<\\/script"]:
    hits = [m.start() for m in re.finditer(re.escape(pat), module)]
    print(pat, "count:", len(hits), "first at char:", hits[0] if hits else None,
          "line:", module[:hits[0]].count("\n")+1 if hits else None)
    if hits:
        print("   ctx:", repr(module[hits[0]-70:hits[0]+70]))
shell = scrolls[mapj["shell"]].decode()
print("shell script tags:", re.findall(r"<script[^>]*>", shell))
print("module script placeholder ctx:", repr(shell[shell.find('__BUILT_MODULE__')-120:shell.find('__BUILT_MODULE__')+40]))
