#!/bin/bash
# Ship-time collision check + nf-repo state.
cd /home/wbic16/nf-repo || exit 1
echo "--- builds/demo35 in nf-repo ---"
ls builds/demo35 2>/dev/null | head; ls builds/demo35/engine/integration 2>/dev/null | head -20
echo "--- git status (short) ---"
git status --short | head -20
echo "--- exo head ---"
git log --oneline -3 exo 2>/dev/null || git log --oneline -3 origin/exo
echo "--- FEATURE-STATUS rows ---"
grep -n "demo3" docs/FEATURE-STATUS.md | tail -8
