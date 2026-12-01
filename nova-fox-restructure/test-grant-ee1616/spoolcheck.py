import glob, re, os
files=sorted(glob.glob("/home/wbic16/nova-phox/giveaway-mail/*.eml"), key=os.path.getmtime)
for f in files:
    head=open(f, errors="replace").read(1200)
    subj=re.search(r'^Subject: (.*)$', head, re.M)
    frm=re.search(r'^From: (.*)$', head, re.M)
    print(os.path.basename(f), "| From:", (frm.group(1) if frm else "?"), "| Subject:", (subj.group(1) if subj else "?"))
