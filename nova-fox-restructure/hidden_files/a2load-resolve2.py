import sys
p = "/home/wbic16/nf-a2-load/builds/demo69/test3.mjs"
lines = open(p).read().split("\n")
start = next(i for i, l in enumerate(lines) if l.startswith("<<<<<<<"))
mid = next(i for i, l in enumerate(lines) if l.startswith("======="))
end = next(i for i, l in enumerate(lines) if l.startswith(">>>>>>>"))
ours = lines[start + 1:mid]
theirs = lines[mid + 1:end]
# trailing line after 'end' must be the shared closing brace of the first block
assert lines[end + 1].strip() == "}", f"unexpected trailing: {lines[end+1]!r}"
resolved = lines[:start] + ours + ["}"] + [""] + theirs + lines[end + 1:]
out = "\n".join(resolved)
assert "<<<<<<<" not in out and ">>>>>>>" not in out
open(p, "w").write(out)
print("resolved ok; move checks:", out.count('check("A2 '), "; load checks:", out.count('check("a2-load'))
