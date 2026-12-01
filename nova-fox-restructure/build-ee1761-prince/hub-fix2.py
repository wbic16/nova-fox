import pathlib, re
p=pathlib.Path.home()/"nf-build-ee1761/builds/demo173/test3.mjs"
s=p.read_text()
# find the failing check context
i=s.find("mesa: the intro card stands under its own name")
print(s[i-200:i+600])
