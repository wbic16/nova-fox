#!/bin/bash
# demo35 recon: nf-env layout, exo head, areas, jenkins jobs
echo "== nf-env =="
ls ~/nf-env/ 2>/dev/null
echo "== areas =="
ls ~/nf-env/areas/ 2>/dev/null
echo "== nf-repo head =="
git -C ~/nf-repo log --oneline -3 2>/dev/null
git -C ~/nf-repo status --porcelain 2>/dev/null | head -20
echo "== builds =="
ls ~/nf-repo/builds/ 2>/dev/null
echo "== demo34 tree =="
ls ~/nf-repo/builds/demo34/ 2>/dev/null | head -30
echo "== ENVIRONMENT manifest =="
cat ~/nf-env/ENVIRONMENT.md 2>/dev/null | head -60
