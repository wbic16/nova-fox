#!/bin/bash
set +e
cd ~/nf-repo || exit 1
for f in index.html game3.js test3.mjs page3.html; do
  git show 50a198764a5ce7dd7d912435d7532966b8c742ec:builds/demo148/$f > /tmp/close1650/$f 2>/dev/null
done
for pat in eco-key ecoKey license License licence key-dialog gumroad Gumroad verifyKey enterKey isTypingTarget toggleBoard; do
  for f in index.html game3.js test3.mjs page3.html; do
    echo "$f $pat: $(grep -o -F "$pat" /tmp/close1650/$f | wc -l)"
  done
done
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
