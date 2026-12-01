#!/bin/bash
set +e
echo "=== DIAG6 PHYSICS DT / CONSOLE GATE / KEY HELPERS ==="
cd ~/nf-repo || exit 1
G=builds/demo110/game3.js
F=builds/demo110/cdp_test3.mjs
echo "--- animate() head (dt compute/clamp) ---"
sed -n '12000,12060p' "$G"
echo "--- physics step block 5740-5830 ---"
sed -n '5740,5830p' "$G"
echo "--- console toggle block 12315-12400 ---"
sed -n '12315,12400p' "$G"
echo "--- does animate/physics gate on console open? grep nfConsole/isOpen in game ---"
grep -n "nfConsole\|isOpen()" "$G" | head -n 40
echo "--- harness key/keyDown/keyUp/sleep helpers ---"
grep -n "async function key\|function keyDown\|function keyUp\|const sleep\|function sleep\|async function conRun" "$F"
for pat in "function sleep" "async function key(" "async function keyDown" "async function keyUp" "async function conRun"; do L=$(grep -n "$pat" "$F" | head -1 | cut -d: -f1); if [ -n "$L" ]; then echo "--- $pat @ $L ---"; sed -n "${L},$((L+22))p" "$F"; fi; done
echo "--- other walk-hold legs in harness (sleep 900 / hypot thresholds) ---"
grep -n "sleep(900)\|sleep(800)\|sleep(1000)\|> 0.5" "$F" | head -n 30
echo "--- runall in game: does it teleport/reset pos? ---"
grep -n "runall" "$G" | head
echo "=== DIAG6 DONE ==="
