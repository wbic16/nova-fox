#!/bin/bash
# s2b-inspect2.sh — nf-env tooling overview (read-only).
set -u
echo "== ENVIRONMENT.md =="
cat ~/nf-env/ENVIRONMENT.md
echo "== bin =="
ls ~/nf-env/bin/
echo "== registry =="
ls ~/nf-env/registry/ 2>/dev/null; cat ~/nf-env/registry/* 2>/dev/null | head -30
