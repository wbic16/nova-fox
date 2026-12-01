#!/bin/bash
set -u
grep -n "Error\|error" /tmp/unit-prefix.log | head; sed -n '880,940p' /tmp/unit-prefix.log; ls ~/nf-build-ee1747/builds/demo171/assets/1743/ | head
