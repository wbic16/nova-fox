#!/bin/bash
# s2b-recon3.sh — nf-area/nf-unit mechanics + s2money area layout.
set -u
echo "== nf-area.sh =="
cat ~/nf-env/bin/nf-area.sh
echo "== nf-unit.sh =="
cat ~/nf-env/bin/nf-unit.sh
echo "== s2money area top =="
ls ~/nf-env/areas/s2money/
echo "== s2money engine/integration =="
ls ~/nf-env/areas/s2money/engine/integration/ 2>/dev/null | head
echo "== is engine/integration a link? =="
ls -la ~/nf-env/areas/s2money/engine/ | head
ls -la ~/nf-env/areas/s2bgate/engine/ | head
