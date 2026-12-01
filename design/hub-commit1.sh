#!/bin/bash
cd /home/wbic16/nf-repo || exit 1
git show --stat e63664f | head -8
rsync -a --delete builds/demo24/ engine/integration/
diff -rq builds/demo24 engine/integration && echo 'integration == demo24'
git add builds/demo24 engine/integration
git status --porcelain | grep -v '^??' | head -5
git -c user.name='Emise' -c user.email='emise@phext.io' commit -q -m "Nova Fox everything ship EE 987: demo24 — Esc menu (demo13) + narration, Joy Voice 1 (demo22) + speedrun (demo16) + Joy banter (demo17, takes hooked as JOY-###) + AWEF scheme preference (demo19) + telling door at registry coordinate 1.1.1/1.1.7/1.1.1 (demo23) merged on the EE 974 tree; unit 429/429 on aletheia-core; e2e via Jenkins nova-fox-e2e (menu 33/0, scheme 30/0, feature probe 32/0; full-suite failures a subset of the pristine demo20 baseline's — the portal cluster is a harness-environment property)" && git log --oneline -1
