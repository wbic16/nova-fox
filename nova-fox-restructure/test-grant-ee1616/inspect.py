import re
src=open("/home/wbic16/nova-phox/gateway.py").read()
# print function names related to giveaway/mail/license
for m in re.finditer(r'^def (\w*giveaway\w*|\w*mail\w*|\w*mint\w*|\w*gift\w*).*', src, re.M):
    print(m.group(0))
print("---routes---")
for m in re.finditer(r'.*giveaway.*', src):
    line=m.group(0).strip()
    if len(line)<220: print(line)
