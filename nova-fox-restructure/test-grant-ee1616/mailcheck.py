import os, subprocess, glob, time
base="/home/wbic16/nova-phox"
spool=os.path.join(base,"giveaway-mail")
print("SPOOL_EXISTS", os.path.isdir(spool))
if os.path.isdir(spool):
    files=sorted(glob.glob(spool+"/*"), key=os.path.getmtime)
    print("SPOOL_FILES", len(files))
    for f in files[-5:]: print(" spool:", os.path.basename(f), int(os.path.getmtime(f)))
try:
    out=subprocess.run(["journalctl","--user","-u","nova-phox-api.service","--since","-30 min","--no-pager","-o","cat"], capture_output=True, text=True, timeout=30)
    lines=[l for l in out.stdout.splitlines() if "giveaway" in l.lower() or "mail" in l.lower()]
    print("JOURNAL_MATCHES", len(lines))
    for l in lines[-20:]:
        # redact anything email-shaped or key-shaped
        import re
        l=re.sub(r'[\w.+-]+@[\w-]+\.[\w.]+','<email>',l)
        l=re.sub(r'NFG-[A-Z0-9-]+','NFG-<key>',l)
        print(" J:", l[:240])
    if out.returncode!=0: print("journal rc", out.returncode, out.stderr[:200])
except Exception as e:
    print("journal err", e)
