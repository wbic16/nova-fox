import os, json, re, sys
base="/home/wbic16/nova-phox"
env={}
try:
    for line in open(os.path.join(base,"gateway.env")):
        line=line.strip()
        if not line or line.startswith("#") or "=" not in line: continue
        k,v=line.split("=",1); env[k.strip()]=v.strip()
except Exception as e:
    print("env read err", e)
print("env keys:", sorted(env.keys()))
for k in sorted(env):
    if "GIVEAWAY" in k or "MAIL" in k or "DKIM" in k or "FROM" in k:
        # do NOT print email values or secrets; only mode/cap/from-domain shape
        v=env[k]
        if "EMAIL" in k or "FROM" in k:
            print(k, "= <redacted, present>" if v else "= <empty>")
        elif "SECRET" in k or "KEY" in k or "TOKEN" in k:
            print(k, "= <redacted>")
        else:
            print(k, "=", v)
claims=os.path.join(base,"giveaway-claims.json")
print("claims file exists:", os.path.exists(claims))
if os.path.exists(claims):
    try:
        d=json.load(open(claims)); print("claims type", type(d).__name__, "len", len(d) if hasattr(d,'__len__') else '?')
        if isinstance(d, dict): print("claims keys", list(d.keys())[:10])
        if isinstance(d, list): print("claim statuses", [c.get('status') for c in d])
    except Exception as e: print("claims parse err", e)
# service status
