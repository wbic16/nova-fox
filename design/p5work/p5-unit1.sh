#!/bin/bash
~/nf-env/bin/nf-unit.sh p5realms 2>&1 | tail -6
grep -c "^FAIL" ~/nf-env/registry/unit-p5realms.log || true
grep "^FAIL" ~/nf-env/registry/unit-p5realms.log | head -20 || true
