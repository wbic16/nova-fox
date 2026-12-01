import glob, re, os
roots=["/home/wbic16/fox-phext-launch/site"]
hits=[]
for root in roots:
    for path in glob.glob(root+"/**", recursive=True):
        if os.path.isfile(path) and path.endswith((".js",".html")):
            try: txt=open(path, errors="replace").read()
            except Exception: continue
            for m in re.finditer(r'.{60}license key.{60}', txt, re.I):
                hits.append((os.path.basename(path), re.sub(r'\s+',' ', m.group(0))[:150]))
            for m in re.finditer(r'.{40}NFG-.{40}', txt):
                hits.append((os.path.basename(path), "NFG literal context: "+re.sub(r'\s+',' ', m.group(0))[:120]))
print("HITS", len(hits))
for h in hits[:25]: print(h[0], "::", h[1])
