#!/bin/bash
set -e
A=~/nf-env/areas/demo33
for f in demo33-edit-economy.py demo33-edit-world2.py demo33-edit-game3a.py demo33-edit-game3b.py demo33-edit-page.py; do cp ~/$f $A/; done
for tree in $A/engine/integration $A/builds/demo34; do
  python3 $A/demo33-edit-economy.py $tree
  python3 $A/demo33-edit-world2.py $tree
  python3 $A/demo33-edit-game3a.py $tree
  python3 $A/demo33-edit-game3b.py $tree
  python3 $A/demo33-edit-page.py $tree
done
