#!/bin/bash
set -e
~/nf-env/bin/nf-area.sh p5base 2>&1 | tail -2 || true
ls ~/nf-env/areas/ | grep p5base
