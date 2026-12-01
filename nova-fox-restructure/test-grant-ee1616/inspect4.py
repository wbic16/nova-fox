import re
src=open("/home/wbic16/nova-phox/gateway.py").read()
for m in re.finditer(r'.*(/api/v2/[a-z0-9\-/]+).*', src):
    line=m.group(0).strip()
    if len(line)<200: print(line)
print("===== claim defs =====")
for m in re.finditer(r'^def (\w*claim\w*|\w*license\w*).*', src, re.M): print(m.group(0))
for m in re.finditer(r'^    def (\w*claim\w*|\w*license\w*).*', src, re.M): print(m.group(0))
