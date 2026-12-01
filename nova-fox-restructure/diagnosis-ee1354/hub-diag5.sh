#!/bin/bash
set -u
echo "=== /tmp/nf-e2e-54 adapted harness ==="
ls -l /tmp/nf-e2e-54/ 2>&1
grep -n "correction\|G again is refused\|window stands open" /tmp/nf-e2e-54/harness.mjs 2>&1 | head -20
grep -n "landed hit sounds" /tmp/nf-e2e-54/harness.mjs 2>&1
echo "=== nf-repo reflog ==="
git -C ~/nf-repo reflog --date=iso 2>&1 | head -15
echo "=== nf-repo HEAD vs origin ==="
git -C ~/nf-repo rev-parse HEAD origin/exo 2>&1
echo "=== sfx contactNoise in bb9ee49 tree (nf-repo) ==="
grep -rn "contactNoise\|contactNoises" ~/nf-repo/builds/demo73 --include="*.js" | grep -v _built | head -40
echo "=== same in f8edfcd tree ==="
grep -rn "contactNoise\|contactNoises" ~/nf-consumer-ee1352/builds/demo73 --include="*.js" | grep -v _built | head -40
echo "=== diff bb9ee49..f8edfcd stat ==="
git -C ~/nf-consumer-ee1352 diff --stat bb9ee49..f8edfcd 2>&1 | tail -20
echo "=== does any landed leg touch sfx/audio/monster contact? ==="
git -C ~/nf-consumer-ee1352 diff bb9ee49..f8edfcd -- builds/demo73/game3.js 2>&1 | grep -nE "^\+|^-" | grep -iE "sfx|audio|noise|contact|hurt|monster" | head -60
