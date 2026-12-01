#!/bin/bash
# Read the feedback-relevant source ranges. Runs ON the hub.
set -u
cd ~/wiki-repair-app || exit 1
F=src/bin/phext_edit.rs
echo "########## form rendering (1700-1830) ##########"
sed -n '1700,1830p' $F
echo "########## submit handler + routing notes (2140,2320) ##########"
sed -n '2140,2320p' $F
