#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== walkThroughRift + crossHomeToNova + waitFor (lines 140-250) ==="
sed -n '140,250p' builds/demo78/cdp_test3.mjs
echo "=== #70 lines 145-190 raw ==="
sed -n '145,190p' /var/lib/jenkins/jobs/nova-fox-e2e/builds/70/log
echo "=== crossing attempt history builds 57-70 ==="
for n in 57 59 60 61 62 63 64 65 66 67 68 69 70; do L=/var/lib/jenkins/jobs/nova-fox-e2e/builds/$n/log; if [ -f "$L" ]; then A=$(grep -c "touch crossing attempt" "$L"); C=$(grep -c "ok  the touch tests cross to Ashfall" "$L"); F=$(grep -c "FAIL  the touch tests cross" "$L"); D=$(grep -o "duration[^<]*" /var/lib/jenkins/jobs/nova-fox-e2e/builds/$n/build.xml 2>/dev/null | head -1); S=$(grep -o "<result>[^<]*" /var/lib/jenkins/jobs/nova-fox-e2e/builds/$n/build.xml 2>/dev/null | head -1); echo "build $n attempts_failed=$A cross_ok=$C cross_fail=$F $S $D"; fi; done
echo "=== #70 earlier flip/rift passes ==="
grep -n "G flips\|ok  walking through the rift\|ok  crossing through\|F-2 correction\|the fox lands on the new ceiling" /var/lib/jenkins/jobs/nova-fox-e2e/builds/70/log | head -n 30
echo "=== #70 gravityState detail interpretation checks in code: known/allowed ==="
grep -n "gravityState" builds/demo78/cdp_test3.mjs | head
echo "=== build durations via REST-less build.xml ==="
for n in 64 68 69 70; do echo -n "build $n: "; grep -o "<duration>[0-9]*" /var/lib/jenkins/jobs/nova-fox-e2e/builds/$n/build.xml 2>/dev/null | head -1; done
