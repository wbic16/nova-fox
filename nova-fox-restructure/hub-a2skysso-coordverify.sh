#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 1
echo "skysso: $(git rev-parse a2-skysso)"
git log --oneline -7 a2-skysso
git merge-base --is-ancestor a2-monster a2-skysso; echo "ancestor_monster_exit=$?"
echo "backup: $(git rev-parse a2-skysso-pre-rebase-546f288 2>&1)"
cd /home/wbic16/nf-a2-skysso && git status --porcelain=v1 -b && git rev-parse HEAD
cd /home/wbic16/nf-a2-consumer && git status --porcelain=v1 -b | head -n 5 && git rev-parse HEAD
echo DONE
