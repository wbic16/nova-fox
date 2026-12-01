#!/bin/bash
set -u
cat /tmp/build-prefix.log
echo "== test T-3 ee derivation =="; sed -n '5280,5300p' ~/nf-build-ee1747/builds/demo171/test3.mjs
