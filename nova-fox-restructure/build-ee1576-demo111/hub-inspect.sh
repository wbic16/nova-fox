#!/bin/bash
set +e
echo "=== INSPECT EE1576 demo110 console-close resume leg START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "--- resume leg lines 2140-2210 ---"
awk 'NR>=2140 && NR<=2210 {printf "%d: %s\n", NR, $0}' builds/demo110/cdp_test3.mjs
echo "--- grep resumePos ---"
grep -n "resumePos\|play resumes unbroken" builds/demo110/cdp_test3.mjs
echo "--- poll idiom: walkThroughRift / crossHomeToNova ---"
grep -n "walkThroughRift\|crossHomeToNova\|A2-HARNESS\|patience\|60000\|60_000" builds/demo110/cdp_test3.mjs | head -60
echo "--- key helpers ---"
grep -n "keyDown\|keyUp\|async function key\|function sleep\|const sleep" builds/demo110/cdp_test3.mjs | head -40
awk 'NR>=120 && NR<=175 {printf "%d: %s\n", NR, $0}' builds/demo110/cdp_test3.mjs
echo "=== INSPECT DONE ==="
