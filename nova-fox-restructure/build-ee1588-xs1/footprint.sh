#!/bin/bash
cd ~/nf-xs1-ee1588/builds || exit 9
diff -rq demo116 demo117 2>/dev/null | grep -v "^Only in demo117" | head -20
echo "--- only-in-117 (top) ---"
diff -rq demo116 demo117 2>/dev/null | grep "^Only in demo117" | head -10
python3 -c "import time; print('EE', (int(time.time())-1795327200)//420+1)"
