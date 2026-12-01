#!/bin/bash
set -u
cd ~/nf-audio-wt/builds/demo146 || exit 10
echo '== toggleRealms =='; grep -n 'function toggleRealms' game3.js; sed -n "$(grep -n 'function toggleRealms' game3.js | head -1 | cut -d: -f1),+8p" game3.js
echo '== dismissSplash =='; grep -n 'function dismissSplash' game3.js; sed -n "$(grep -n 'function dismissSplash' game3.js | head -1 | cut -d: -f1),+10p" game3.js
echo '== startIntro =='; grep -n 'function startIntro\|function closeIntro' game3.js; sed -n "$(grep -n 'function startIntro' game3.js | head -1 | cut -d: -f1),+14p" game3.js
echo '== sfx.hurt sites =='; grep -n 'sfx\.hurt()' game3.js
echo '== renderGuide sig =='; grep -n 'function renderGuide' game3.js
echo '== HUM root =='; grep -n 'HUM_ROOT_HZ\|HUM_SCALE' world.js | head -4
echo '== BLOCK names =='; grep -n 'export const BLOCK' world.js; sed -n "$(grep -n 'export const BLOCK' world.js | head -1 | cut -d: -f1),+6p" world.js
echo '== test3 imports =='; sed -n '1,40p' test3.mjs
echo '== lite_e2e head =='; sed -n '1,50p' lite_e2e.mjs
echo '== MR-ENTRY =='; sed -n '1,40p' ~/nf-audio-wt/MR-ENTRY.md
