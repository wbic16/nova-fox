#!/bin/bash
set -u
grep -n "GUARDIAN_BODY_HALF_BLOCKS = 0.8" -B 12 ~/nf-build-ee1747/builds/demo171/world.js | head -20
