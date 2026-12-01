#!/bin/bash
set +e
cd ~/nf-repo || exit 1
grep -n "async function waitFor\|function waitFor" builds/demo110/cdp_test3.mjs
awk 'NR>=80 && NR<=120 {printf "%d: %s\n", NR, $0}' builds/demo110/cdp_test3.mjs
echo "--- sleep(900) occurrences ---"
grep -n "sleep(900)" builds/demo110/cdp_test3.mjs
echo "--- touch poll idiom 1500-1530 ---"
awk 'NR>=1500 && NR<=1530 {printf "%d: %s\n", NR, $0}' builds/demo110/cdp_test3.mjs
