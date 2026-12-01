#!/bin/bash
set +e
AWS="wbic16@100.78.221.38"
SSHOPTS="-o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new"
timeout 120 scp $SSHOPTS /tmp/install.sh.new $AWS:fox-phext-launch/.install.sh.new 2>&1; echo "scp_new_exit=$?"
timeout 180 ssh $SSHOPTS $AWS 'bash -s' < /tmp/aws-apply.sh 2>&1; echo "aws_apply_exit=$?"
echo "=== SLOT vs HUB LITE DIFF ==="
timeout 120 scp $SSHOPTS $AWS:fox-phext-launch/site/index.html /tmp/slot-index-patched.html 2>&1; echo "scp_slot_exit=$?"
sha256sum /tmp/slot-index-patched.html ~/nf-ship-ee1360/builds/demo73/lite.html
diff ~/nf-ship-ee1360/builds/demo73/lite.html /tmp/slot-index-patched.html; echo "diff_exit=$? (1 = differences shown above)"
echo "=== HUB DONE ==="
