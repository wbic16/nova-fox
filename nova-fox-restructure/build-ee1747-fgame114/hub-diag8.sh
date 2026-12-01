#!/bin/bash
set -u
T=~/nf-build-ee1747/builds/demo171/test3.mjs
echo "=== F41 rush context ==="; sed -n '11990,12060p' "$T"
echo "=== F51-8 context ==="; sed -n '12660,12720p' "$T"
echo "=== F61 context ==="; sed -n '13180,13270p' "$T"
