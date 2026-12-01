#!/bin/bash
set -u
head -40 /tmp/unit-prefix.log
grep -n "manifest" ~/nf-build-ee1747/builds/demo171/test3.mjs | head
ls ~/nf-ship-ee1743/builds/demo170/assets/
ls ~/nf-build-ee1736/builds/demo169/assets/ 2>/dev/null; grep -n "assets/" ~/nf-build-ee1736/builds/demo169/test3.mjs | head -5
