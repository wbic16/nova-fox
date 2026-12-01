#!/bin/bash
set +e
echo "=== console60 head 60 lines ==="
sed -n '1,60p' /tmp/nf1376/console60.txt
echo "=== console59 head 30 ==="
sed -n '1,30p' /tmp/nf1376/console59.txt
echo "=== console62 head 30 ==="
sed -n '1,30p' /tmp/nf1376/console62.txt
