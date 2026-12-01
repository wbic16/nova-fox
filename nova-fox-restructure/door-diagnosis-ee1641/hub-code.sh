#!/bin/bash
set +e
D=~/nf-consumer-ee1638/builds/demo145
echo "=== cdp_test3.mjs 140-290 walkThroughRift/crossHome/waitFor ==="
sed -n '140,290p' $D/cdp_test3.mjs | cat -n | sed "s/^/L140+/"
echo "=== cdp 540-600 first crossings ==="
sed -n '540,600p' $D/cdp_test3.mjs
echo "=== cdp 760-880 standing door section ==="
sed -n '760,880p' $D/cdp_test3.mjs
