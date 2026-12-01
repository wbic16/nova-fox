#!/bin/bash
# Wiki repair recon 4 (EE 1536) — read-only, hub. Map phext_edit.rs wiki surface.
set -u
cd ~/work/phext-lattice
f=src/bin/phext_edit.rs
wc -l $f
echo "== wiki mentions (line numbers) =="
grep -n "wiki" $f | head -80
echo "== route registrations =="
grep -n '"/api\|"/wiki\|route(' $f | head -80
