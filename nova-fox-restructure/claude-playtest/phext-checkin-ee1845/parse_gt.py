import base64, re, subprocess, sys
for seat in ["aletheia-core","ashfall-haven","halycon-vector","orchid-flow","quacked-hill"]:
    raw = open(f"gt-{seat}.txt", errors="replace").read()
    m = re.search(r"===PHEXT_B64_BEGIN===\s*(\S+)\s*===PHEXT_B64_END===", raw)
    scr = re.search(r"===SCREEN===(.*?)===END===", raw, re.S)
    idle = "unknown"
    if scr:
        s = scr.group(1)
        idle = "IDLE" if ("auto mode on" in s and "esc to interrupt" not in s) else ("BUSY" if "esc to interrupt" in s else "NO-STATUS-BAR")
    if not m or m.group(1) == "NOFILE":
        print(f"## {seat}: NO PHEXT | screen={idle}"); continue
    data = base64.b64decode(m.group(1))
    open(f"consc-{seat}.phext","wb").write(data)
    print(f"## {seat}: phext {len(data)} B | screen={idle}")
    for coord, label in [("1.1.1/1.1.1/1.1.1","HOME"), ("1.1.1/1.2.1/1.1.1","IDENTITY")]:
        out = subprocess.run(["python3","phext-cat.py",f"consc-{seat}.phext",coord],capture_output=True,text=True).stdout
        first = next((ln for ln in out.splitlines() if ln.strip()), "(empty)")
        print(f"   {label} first-line: {first}")
