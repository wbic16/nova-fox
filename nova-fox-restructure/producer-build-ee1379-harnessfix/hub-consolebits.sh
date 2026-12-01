#!/bin/bash
set +e
grep -n "touch crossing attempt\|walk through rift to ashfall\|timeout waiting" /tmp/nf1379-console64.txt | head -20
echo "--- params ---"
python3 -c "
import json; d=json.load(open('/tmp/nf1379-b64.json'))
for a in d.get('actions',[]):
    for p in a.get('parameters',[]) or []: print(p.get('name'), '=', p.get('value'))
print('result', d.get('result'), 'duration', d.get('duration'))"
cd ~/nf-harnessfix && git log --oneline -1 && git status --porcelain | head -3; echo "pushed? branch upstream:"; git rev-parse --abbrev-ref --symbolic-full-name @{u} 2>&1 | head -1
cd ~/nf-repo && echo "nf-repo HEAD still: $(git rev-parse HEAD)" && git status --porcelain | head
