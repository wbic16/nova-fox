#!/bin/bash
cd /home/wbic16/nf-repo || exit 1
rm -rf builds/demo24/__pycache__ engine/integration/__pycache__
git add -A builds/demo24 engine/integration
git -c user.name='Emise' -c user.email='emise@phext.io' commit -q --amend --no-edit
git ls-files builds/demo24 engine/integration | grep -c pycache || echo 'pycache: 0 tracked'
git log --oneline -1
diff -rq builds/demo24 engine/integration && echo 'integration == demo24'
