#!/bin/bash
cat ~/nf-env/ENVIRONMENT.md
echo ---BIN---
ls ~/nf-env/bin/
echo ---REGISTRY---
sed -n '1,120p' ~/nf-repo/docs/SCROLL-REGISTRY.md
