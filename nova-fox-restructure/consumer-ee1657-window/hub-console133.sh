#!/bin/bash
set +e
cat /tmp/e2e133-console.txt
echo "--- stress summary copy ---"
cat /tmp/c1657-stress-summary-demo154.json 2>/dev/null | head -c 3000; echo
