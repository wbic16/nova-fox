#!/bin/bash
set -u
python3 - <<'PY'
p="/tmp/a2m/work_test3.mjs"
lines=open(p).read().splitlines(keepends=True)
# find markers
start=[i for i,l in enumerate(lines) if l.startswith("<<<<<<<")][0]
mid=[i for i,l in enumerate(lines) if l.startswith("=======")][0]
end=[i for i,l in enumerate(lines) if l.startswith(">>>>>>>")][0]
print("start,mid,end (0-based)",start,mid,end)
print("--- 10 lines before start ---")
print("".join(lines[max(0,start-10):start]))
print("--- 30 lines after end ---")
print("".join(lines[end+1:end+31]))
print("--- last 8 lines of theirs side ---")
print("".join(lines[mid+1:end][-8:]))
print("--- last 8 lines of ours side ---")
print("".join(lines[start+1:mid][-8:]))
# Resolve: ours side then theirs side, markers removed
resolved=lines[:start]+lines[start+1:mid]+lines[mid+1:end]+lines[end+1:]
open("/tmp/a2m/resolved_test3.mjs","w").write("".join(resolved))
print("resolved lines",len(resolved))
PY
echo "resolved check count: $(grep -c 'check(' /tmp/a2m/resolved_test3.mjs)"
grep -n 'A2-MOVE\|A2-LOAD\|A2-MONSTER\|A2-GRAV' /tmp/a2m/resolved_test3.mjs | head -40
cp /tmp/a2m/resolved_test3.mjs /home/wbic16/nf-a2-monster/builds/demo69/test3.mjs
cd /home/wbic16/nf-a2-monster && git status --porcelain && git diff --stat
