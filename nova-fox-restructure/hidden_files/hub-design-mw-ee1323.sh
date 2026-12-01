#!/bin/bash
# Read-only verifier EE1323 Music Wiring DESIGN - runs ON aletheia-core
# No edits/commits/push/stamp/stage, no Jenkins, no credential files, no git fetch (ls-remote only)
set +e
EXPECTED='e12f0bf964ae4b59672696cc2ea9ff6f7e444820'
echo "=== 0 TIME ==="
NOW=$(date +%s); EE=$(( (NOW - 1795327200)/420 + 1 ))
echo "now_unix=$NOW utc=$(date -u '+%Y-%m-%d %H:%M:%S %Z') cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z') EE_NOW=$EE host=$(hostname) user=$(whoami)"
echo "=== 1 EXO TIP nf-gfix / nf-repo ==="
for R in ~/nf-gfix ~/nf-repo; do
  echo "--- REPO $R ---"
  if [ -d "$R/.git" ] || [ -d "$R" ]; then
    LSR=$(git -C "$R" ls-remote origin exo 2>&1); echo "lsremote: $LSR"
    LH=$(echo "$LSR" | awk '{print $1}'); echo "lsremote_hash=$LH expected=$EXPECTED"
    if [ "$LH" = "$EXPECTED" ]; then echo "EXO_EQUALS_EXPECTED_e12f0bf=YES repo=$R"; else echo "EXO_EQUALS_EXPECTED_e12f0bf=NO repo=$R"; fi
    echo "branch=$(git -C "$R" branch --show-current 2>&1) HEAD=$(git -C "$R" rev-parse HEAD 2>&1) origin_exo_localref=$(git -C "$R" rev-parse origin/exo 2>&1)"
    git -C "$R" log -5 --format='%H %ci %s' HEAD 2>&1
    git -C "$R" status -sb 2>&1 | head -20
  else echo "REPO_ABSENT $R explicit"; fi
done
echo "all_nf_dirs:"; ls -d ~/nf-* 2>&1
# pick repo containing demo72 at expected head: prefer nf-gfix
REPO=~/nf-gfix; [ -d ~/nf-gfix/builds/demo72 ] || REPO=~/nf-repo
echo "CHOSEN_REPO_FOR_DEMO72=$REPO"
D="$REPO/builds/demo72"
echo "=== 2 DEMO72 at $D ==="
if [ -d "$D" ]; then
  echo "demo72_exists=YES"
  ls -la "$D" 2>&1 | head -80
  echo "--- file list (maxdepth 2) ---"; find "$D" -maxdepth 2 -type f 2>/dev/null | sort | head -120
  echo "--- index.html ---"
  if [ -f "$D/index.html" ]; then sha256sum "$D/index.html"; stat -c '%s %y' "$D/index.html"; echo "NF_SHIP_EE values:"; grep -o 'NF_SHIP_EE:[0-9]*' "$D/index.html" | sort | uniq -c; echo "NF_SHIP_EE_total=$(grep -o 'NF_SHIP_EE' "$D/index.html" | wc -l)"; fi
  echo "--- paletteFor / derivedPaletteFor (world.js game3.js + all js/html) ---"
  for f in "$D/world.js" "$D/game3.js"; do echo "FILE $f exists=$(test -f "$f" && echo yes || echo no)"; if [ -f "$f" ]; then grep -n 'derivedPaletteFor\|paletteFor' "$f" 2>&1 | head -60; echo "counts $f derivedPaletteFor=$(grep -o 'derivedPaletteFor' "$f"|wc -l) paletteFor=$(grep -o 'paletteFor' "$f"|wc -l)"; fi; done
  echo "grep_all_js_html:"; grep -rn 'derivedPaletteFor\|paletteFor' "$D" --include='*.js' --include='*.html' --include='*.mjs' 2>/dev/null | head -80
  echo "--- REALM_PALETTES ---"
  grep -rn 'REALM_PALETTES' "$D" --include='*.js' --include='*.html' --include='*.mjs' 2>/dev/null | head -40
  echo "REALM_PALETTES_block_context:"
  for f in $(grep -rln 'REALM_PALETTES' "$D" --include='*.js' --include='*.html' 2>/dev/null | head -5); do echo "FILE $f"; grep -n -A 25 'REALM_PALETTES' "$f" | head -60; done
  echo "color_field_check: look for sky/ground/fog/accent hex fields near REALM_PALETTES"
  grep -rn -A 25 'REALM_PALETTES' "$D" --include='*.js' --include='*.html' 2>/dev/null | grep -i -E 'sky|ground|fog|accent|color|#[0-9a-fA-F]{6}' | head -40; echo "color_field_grep_end (empty=no color fields in block)"
  echo "--- sfx object ---"
  grep -rn -E '(\bsfx\s*=|const sfx|let sfx|var sfx|sfx\s*:\s*\{|window\.sfx)' "$D" --include='*.js' --include='*.html' 2>/dev/null | head -30
  echo "sfx_total_occurrences=$(grep -rho 'sfx' "$D" --include='*.js' --include='*.html' 2>/dev/null | wc -l)"
  grep -rn 'sfx\.' "$D" --include='*.js' --include='*.html' 2>/dev/null | head -30
  echo "--- hooks openRift closeRift beginTransit endTransit battleOn ---"
  for h in openRift closeRift beginTransit endTransit battleOn; do echo "HOOK $h count=$(grep -rho "$h" "$D" --include='*.js' --include='*.html' --include='*.mjs' 2>/dev/null | wc -l)"; grep -rn "$h" "$D" --include='*.js' --include='*.html' --include='*.mjs' 2>/dev/null | head -12; done
  echo "--- music object (expected ABSENT) ---"
  echo "music_word_count=$(grep -rho -i 'music' "$D" --include='*.js' --include='*.html' 2>/dev/null | wc -l)"
  grep -rn -i -E '(\bmusic\s*=|const music|let music|music\s*:\s*\{|window\.music|MusicSystem|createMusic)' "$D" --include='*.js' --include='*.html' 2>/dev/null | head -30; echo "music_object_grep_end (empty=absent)"
  grep -rn -i 'music' "$D" --include='*.js' --include='*.html' 2>/dev/null | head -30; echo "music_any_grep_end"
  echo "--- narration queue surface ---"
  grep -rn -i -E 'narrat|speechQueue|narrationQueue|enqueue.*(speech|narrat)|speak\(' "$D" --include='*.js' --include='*.html' 2>/dev/null | head -60
  echo "narration_count=$(grep -rho -i 'narrat' "$D" --include='*.js' --include='*.html' 2>/dev/null | wc -l) queue_count=$(grep -rho -i 'queue' "$D" --include='*.js' --include='*.html' 2>/dev/null | wc -l)"
else echo "DEMO72_ABSENT explicit at $D"; fi
echo "=== 3 MUSIC LANDING ~/nova-fox-music ==="
M=~/nova-fox-music
if [ -d "$M" ]; then
  echo "music_dir_exists=YES $M"
  find "$M" -maxdepth 2 -type f 2>/dev/null | sort | head -120
  echo "--- ls -la ---"; ls -la "$M" 2>&1 | head -80
  if [ -f "$M/MANIFEST.md" ]; then echo "MANIFEST sha256:"; sha256sum "$M/MANIFEST.md"; echo "MANIFEST_expected_d9624ffe=d9624ffeb9f31f2aeba606234d34d2913dcb6f95e2676b4984da2d4a5c5cc8f3"; H=$(sha256sum "$M/MANIFEST.md"|awk '{print $1}'); if [ "$H" = "d9624ffeb9f31f2aeba606234d34d2913dcb6f95e2676b4984da2d4a5c5cc8f3" ]; then echo "MANIFEST_MATCHES_EE1322=YES"; else echo "MANIFEST_MATCHES_EE1322=NO actual=$H"; fi; echo "MANIFEST lines=$(wc -l < "$M/MANIFEST.md") rows_table=$(grep -c '^|' "$M/MANIFEST.md")"; echo "--- MANIFEST head ---"; head -60 "$M/MANIFEST.md"; else echo "MANIFEST_ABSENT explicit"; fi
  echo "--- tracks 01-12 presence (any ext) ---"
  for n in 01 02 03 04 05 06 07 08 09 10 11 12; do echo "TRACK $n:"; find "$M" -type f -name "*$n*" 2>/dev/null | head -10; done
  echo "--- OGG files ---"; find "$M" -type f -iname '*.ogg' 2>/dev/null | sort | while read f; do stat -c '%s %n' "$f"; done; echo "ogg_count=$(find "$M" -type f -iname '*.ogg' 2>/dev/null | wc -l)"
  echo "--- all audio files ---"; find "$M" -type f \( -iname '*.ogg' -o -iname '*.mp3' -o -iname '*.wav' -o -iname '*.flac' \) 2>/dev/null | sort | while read f; do stat -c '%s %n' "$f"; done
else echo "MUSIC_DIR_ABSENT explicit ~/nova-fox-music does not exist"; ls -d ~/nova* ~/*music* 2>&1; fi
echo "=== 4 REBASE-NEEDED / MERGE REQUEST markers ==="
echo "--- hub home *.md ---"
grep -n 'REBASE-NEEDED\|MERGE REQUEST\|MERGE-REQUEST' ~/*.md 2>/dev/null | head -40; echo "home_md_hits=$(grep -l 'REBASE-NEEDED' ~/*.md 2>/dev/null | wc -l) rebase_files"
echo "home_REBASE_count=$(grep -h 'REBASE-NEEDED' ~/*.md 2>/dev/null | wc -l) home_MERGE_REQUEST_count=$(grep -h 'MERGE REQUEST' ~/*.md 2>/dev/null | wc -l)"
for w in ~/nf-*; do if [ -d "$w" ]; then c=$(grep -rn 'REBASE-NEEDED' "$w" --exclude-dir=.git 2>/dev/null | wc -l); m=$(grep -rn 'MERGE REQUEST' "$w" --exclude-dir=.git 2>/dev/null | wc -l); echo "WORKTREE $w REBASE=$c MERGE_REQUEST=$m"; grep -rn 'REBASE-NEEDED' "$w" --exclude-dir=.git 2>/dev/null | head -5; fi; done
echo "=== 5 DEMO73 existence ==="
for R in ~/nf-*; do if [ -d "$R" ]; then if [ -d "$R/builds/demo73" ]; then echo "DEMO73_EXISTS YES $R/builds/demo73"; ls "$R/builds/demo73" | head; else echo "DEMO73_ABSENT $R/builds/demo73 explicit"; fi; fi; done
find ~ -maxdepth 4 -type d -name demo73 2>/dev/null | head -20; echo "find_demo73_done (empty above = none in maxdepth4)"
echo "builds_listing_gfix:"; ls ~/nf-gfix/builds/ 2>&1 | tail -20
echo "=== DONE ==="
