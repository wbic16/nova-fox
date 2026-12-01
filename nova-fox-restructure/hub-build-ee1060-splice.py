#!/usr/bin/env python3
"""Splice demo37 forms.js into _built_module3.mjs and index.html,
exactly as build3.py inlines it (re.sub ^export ), without a rebuild.
Verifies narration/intro spans (everything outside the forms span)
stay byte-identical to demo36, and NF_SHIP_EE:974 stays exactly once."""
import re, pathlib, hashlib
repo = pathlib.Path("/home/wbic16/nf-repo/builds")
d36, d37 = repo / "demo36", repo / "demo37"

def inline(p):
    return re.sub(r"^export ", "", p.read_text(encoding="utf-8"), flags=re.M)

old_forms = inline(d36 / "forms.js")
new_forms = inline(d37 / "forms.js")
assert old_forms != new_forms

for name in ("_built_module3.mjs", "index.html"):
    target = d37 / name
    data = target.read_bytes().decode("utf-8")
    n = data.count(old_forms)
    assert n == 1, f"{name}: old forms span count {n}"
    data2 = data.replace(old_forms, new_forms, 1)
    target.write_bytes(data2.encode("utf-8"))
    print(name, "spliced, chars", len(data), "->", len(data2))

# verify outside-forms bytes identical demo36 vs demo37 index
def split_forms(data):
    s = data.find("// ===== player forms:")
    e = data.find("// ===== player ideas:", s)
    assert s > 0 and e > s
    return data[:s], data[e:]
i36 = (d36 / "index.html").read_bytes()
i37 = (d37 / "index.html").read_bytes()
a36, b36 = split_forms(i36.decode("utf-8"))
a37, b37 = split_forms(i37.decode("utf-8"))
print("prefix_identical", a36 == a37, len(a36))
print("suffix_identical_narration_intact", b36 == b37, len(b36))
print("index37_bytes", len(i37), "sha256", hashlib.sha256(i37).hexdigest())
print("NF_SHIP_EE974_count", i37.decode("utf-8").count("NF_SHIP_EE:974"))
print("NF_total", len(re.findall(rb"NF_SHIP_EE:\d+", i37)))
m37 = (d37 / "_built_module3.mjs").read_bytes()
print("module37_bytes", len(m37), "sha256", hashlib.sha256(m37).hexdigest())
# module embedded in index must equal the module file's forms span too
print("module_forms_new_present", new_forms in m37.decode("utf-8"), new_forms in i37.decode("utf-8"))
print("SPLICE_OK")
