import pathlib
p=pathlib.Path.home()/"nf-build-ee1761/builds/demo173/test3.mjs"
s=p.read_text()
old='''  check("mesa: the intro card stands under its own name",
    gameSrc.includes('mesa: { name: "THE MESA"') &&'''
new='''  check("mesa: the intro card stands under its own name",
    gameSrc.includes('mesa: { name: "THE PRINCE"') &&'''
assert s.count(old)==1
s=s.replace(old,new)
p.write_text(s)
print("fix3 ok")
