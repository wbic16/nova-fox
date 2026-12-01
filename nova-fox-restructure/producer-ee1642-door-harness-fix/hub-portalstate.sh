#!/bin/bash
set +e
P=~/nf-producer-ee1642-doorfix/builds/demo147/game3.js
grep -n "portalState" $P | head -5
awk '/portalState\(\) *\{|portalState: *function|function portalState|portalState = /{found=NR} END{print found}' $P
N=$(grep -n "crosses" $P | head -20)
echo "$N"
echo "--- portalState body ---"
grep -n "portalState" $P | head -3
sed -n "$(grep -n 'portalState()' $P | head -1 | cut -d: -f1),+25p" $P
