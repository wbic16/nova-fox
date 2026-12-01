#!/bin/bash
set -e
A=~/nf-env/areas/demo33
for f in demo33-edit-economy.py demo33-edit-world2.py demo33-edit-game3a.py demo33-edit-game3b.py demo33-edit-page.py; do cp ~/$f $A/; done
# engine/integration already has the economy patch (apply3 landed it)
for script in demo33-edit-world2.py demo33-edit-game3a.py demo33-edit-game3b.py demo33-edit-page.py; do
  python3 $A/$script $A/engine/integration
done
for script in demo33-edit-economy.py demo33-edit-world2.py demo33-edit-game3a.py demo33-edit-game3b.py demo33-edit-page.py; do
  python3 $A/$script $A/builds/demo34
done
