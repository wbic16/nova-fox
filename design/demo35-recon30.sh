#!/bin/bash
G=/home/wbic16/nf-env/areas/demo35/engine/integration/game3.js
grep -n "dashUntil = " "$G"
grep -n "dashQueued" "$G" | head -8
