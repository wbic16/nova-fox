#!/bin/bash
set +e
echo "home ls:"; ls -d ~/nf* ~/*/builds/demo170 2>/dev/null; ls ~ | head -60
echo "=== nf-repo top ==="; ls ~/nf-repo | head -80
echo "=== nf-repo builds max ==="; ls ~/nf-repo/builds 2>/dev/null | sort -V | tail -20
echo "=== find demo170 shallow ==="; find ~ -maxdepth 4 -type d -name demo170 2>/dev/null | head -20
echo "=== find world.js shallow ==="; find ~/nf-repo -maxdepth 3 -name world.js 2>/dev/null | head -20; ls ~/nf-repo/*.js 2>/dev/null | head
echo "=== git ls-tree exo top ==="; cd ~/nf-repo && git ls-tree --name-only origin/exo | head -80
echo "=== git ls-tree builds ==="; git ls-tree --name-only origin/exo builds/ 2>/dev/null | tail -20
