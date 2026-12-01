#!/bin/bash
ls ~/nf-env/areas/
echo ---PORTS---
cat ~/nf-env/registry/ports.tsv
echo ---JENKINS-DIR---
ls ~/nf-env/jenkins/ | head -30
echo ---P2DIG---
ls ~/nf-env/areas/p2dig/ 2>/dev/null
ls ~/nf-env/areas/p2dig/engine/integration/ 2>/dev/null | head -20
echo ---NF-AREA---
cat ~/nf-env/bin/nf-area.sh
echo ---NF-UNIT---
cat ~/nf-env/bin/nf-unit.sh
