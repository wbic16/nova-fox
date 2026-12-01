#!/bin/bash
set -u
D=~/nf-build-ee1736/builds/demo169
cd "$D"
node test3.mjs > /tmp/test1736b.log 2>&1; echo "unit_exit:$?"
tail -3 /tmp/test1736b.log
grep "FAIL" /tmp/test1736b.log | head
