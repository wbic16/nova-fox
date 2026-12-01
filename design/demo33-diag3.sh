#!/bin/bash
A=~/nf-env/areas/demo33
ls $A/engine/integration/build3.py $A/builds/demo34/build3.py 2>&1
diff -q $A/engine/integration/build3.py $A/builds/demo34/build3.py && echo BUILD3-COPIES-MATCH
python3 - <<'EOF'
import re, pathlib
A = pathlib.Path.home() / "nf-env/areas/demo33/engine/integration"
for f in ["game3.js", "world.js", "economy.js", "forms.js"]:
    s = (A / f).read_text()
    block = sum(len(m.group(0)) for m in re.finditer(r"/\*.*?\*/", s, re.S))
    lines = sum(len(m.group(0)) for m in re.finditer(r"(?m)^[ \t]*//[^\n]*$", s))
    print(f"{f}: block {block} B, full-line // {lines} B")
EOF
sed -n '100,135p' $A/builds/demo34/build3.py
