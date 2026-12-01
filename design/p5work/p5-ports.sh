#!/bin/bash
cat ~/nf-env/registry/ports.tsv 2>/dev/null
echo "--- listening 9xxx:"
ss -ltn | grep -oE "127\.0\.0\.1:9[0-9]{3}" | sort -u
