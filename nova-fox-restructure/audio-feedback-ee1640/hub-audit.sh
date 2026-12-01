#!/bin/bash
set -u
cd ~/nf-cadence-wt/builds/demo142 || exit 10
printf 'TREE demo142 HEAD '; git -C ~/nf-cadence-wt rev-parse HEAD
printf '\nFILES SIZES\n'; wc -l game3.js world.js page3.html test3.mjs build3.py music.js 2>/dev/null || true
printf '\nAUDIO SYMBOLS / CALLS IN GAME3\n'; grep -nE 'sfx\.|AudioContext|webkitAudio|play[A-Z]|sound|Sound|hum|Hum|BEAT-|cue|tone\(|noise\(|oscillator|createOscillator|new Audio|mp3|ogg|wav' game3.js | sed -n '1,520p'
printf '\nSFX OBJECT REGION\n'; grep -n 'const sfx\|let sfx\|var sfx\|sfx =' game3.js | head -30
printf '\nFUNCTION INDEX RELEVANT\n'; grep -nE '^function (try|open|toggle|start|step|do|on|play|fire|cast|use|make|handle|submit|render|draw|update|move|jump|land|strike|attack|collect|meet|complete|tune|cross|portal|door|board|sign|quest|sand|glass|shape|melt|pulse|dance)' game3.js | sed -n '1,400p'
printf '\nKEYWORDS VERB CALL SITES\n'; grep -nE 'jump\(|land\(|step\(|hurt\(|monsterHurt|monsterMorph|strike|collect|portal|tune|door|toggleBoard|toggleIdeas|auth|quest|sand|glass|pulse|dance|startIntro|renderGuide|drawPortrait|speakingId' game3.js | sed -n '1,900p'
printf '\nBUILD AUDIO / ASSETS\n'; grep -nE 'audio|mp3|ogg|wav|music|voice|narration|assets' build3.py page3.html | sed -n '1,400p'
printf '\nTEST AUDIO PINS\n'; grep -nEi 'audio|sfx|sound|hum|jump|land|step|dance|pulse|portal|collect|quest|melt|glass|door|board|auth' test3.mjs | sed -n '1,700p'
