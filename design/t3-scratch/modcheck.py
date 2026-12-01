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
for pat in [r"^\s*import\s", r"import\s*\(", r"import\.meta", r"^\s*export\s"]:
    hits = re.findall(pat, module, re.M)
    print(pat, "->", len(hits))
