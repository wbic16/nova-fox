#!/bin/bash
set -u
cd ~/nf-build-ee1797/builds/demo179 || exit 1
echo "##### GAME: applyStrikeHit 8290,8330"
sed -n '8290,8330p' game3.js
echo "##### GAME: tryStrike 8400,8450"
sed -n '8400,8450p' game3.js
echo "##### GAME: syncBouncer full + dispatch"
sed -n '6595,6640p' game3.js
sed -n '6795,6812p' game3.js
echo "##### GAME: cuteMotion head"
sed -n '6260,6280p' game3.js
echo "##### GAME: intros + introKindKey"
sed -n '6141,6165p' game3.js
sed -n '6188,6202p' game3.js
