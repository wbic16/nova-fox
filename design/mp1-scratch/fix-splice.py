#!/usr/bin/env python3
"""Splice the builders-secret assignment from p6-jenkins.py into
mp1-jenkins.py, located by AST (never printed), then verify."""
import ast

src = open("/home/wbic16/p6-jenkins.py").read()
tree = ast.parse(src)
seg = None
for node in ast.walk(tree):
    if isinstance(node, ast.Assign) and any(
            isinstance(t, ast.Name) and t.id == "secret" for t in node.targets):
        seg = ast.get_source_segment(src, node)
        break
assert seg, "no secret assignment found in p6-jenkins.py"

p = "/home/wbic16/mp1-files/mp1-jenkins.py"
s = open(p).read()
assert "secret = <redacted>" in s, "placeholder missing"
assert "JOBS" not in s, "file is not the clean MP-1 script"
s = s.replace("secret = <redacted>", seg)
ast.parse(s)
open(p, "w").write(s)
print("splice ok; mp1-jenkins.py parses, lines:", len(s.splitlines()))
