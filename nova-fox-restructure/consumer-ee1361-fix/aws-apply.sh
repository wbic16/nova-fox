#!/bin/bash
set +e
EE=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))
echo "=== AWS APPLY EE=$EE now=$(date -Is) ==="
LAUNCH="$HOME/fox-phext-launch"
ORIG_SHA=38235f8277b69b58f9e9a4cde8fcb6a7e96d705d96f77f7cd2930cab823b36c6
NEW_SHA=7879bce760763dda9ba423a56d9f2efc08e64f52ce339217948d4205d012b742
echo "--- webroot BEFORE (read-only evidence) ---"
sha256sum /sites/web/fox.phext.io/index.html; ls /sites/web/fox.phext.io/assets/
echo "--- 1. install.sh backup + replace ---"
CUR=$(sha256sum "$LAUNCH/install.sh" | awk '{print $1}')
echo "current_install_sha=$CUR"
[ "$CUR" = "$ORIG_SHA" ] || { echo "ABORT: install.sh sha mismatch"; exit 1; }
cp -p "$LAUNCH/install.sh" "$LAUNCH/install.sh.bak-ee$EE"
echo "backup:"; sha256sum "$LAUNCH/install.sh.bak-ee$EE"; ls -l "$LAUNCH/install.sh.bak-ee$EE"
NEWSHA=$(sha256sum "$LAUNCH/.install.sh.new" | awk '{print $1}')
echo "uploaded_new_sha=$NEWSHA"
[ "$NEWSHA" = "$NEW_SHA" ] || { echo "ABORT: uploaded install.sh.new sha mismatch"; exit 1; }
bash -n "$LAUNCH/.install.sh.new" || { echo "ABORT: syntax"; exit 1; }
chmod 775 "$LAUNCH/.install.sh.new"
mv "$LAUNCH/.install.sh.new" "$LAUNCH/install.sh"
echo "installed:"; sha256sum "$LAUNCH/install.sh"; stat -c '%U:%G %a %s %n' "$LAUNCH/install.sh"
diff -u "$LAUNCH/install.sh.bak-ee$EE" "$LAUNCH/install.sh" | head -80
echo "--- 2. fullUrl patch on slot index.html ---"
SLOT="$LAUNCH/site/index.html"
BEFORE=$(sha256sum "$SLOT" | awk '{print $1}'); echo "slot_before_sha=$BEFORE"
CNT=$(grep -c '"fullUrl": "index.html"' "$SLOT"); echo "fullUrl_old_count=$CNT"
[ "$CNT" = "1" ] || { echo "ABORT: fullUrl entry does not occur exactly once"; exit 1; }
sed -i 's/"fullUrl": "index.html"/"fullUrl": "nova-fox-full.html"/' "$SLOT"
AFTER=$(sha256sum "$SLOT" | awk '{print $1}'); echo "slot_after_sha=$AFTER"
echo "fullUrl_new_count=$(grep -c '"fullUrl": "nova-fox-full.html"' "$SLOT") fullUrl_old_count_now=$(grep -c '"fullUrl": "index.html"' "$SLOT" || true)"
grep -o '"fullUrl": "[^"]*"' "$SLOT"
echo "--- smoke-parser check on patched slot index ---"
PKG=$(sed -n 's/.*"packageUrl": "\([^"]*\)".*/\1/p' "$SLOT" | head -1); echo "PKG=$PKG"
COVER=$(sed -n 's/.*<img id="nf-cover-poster" src="\([^"]*\)".*/\1/p' "$SLOT" | head -1); echo "COVER=$COVER"
echo "--- 3. slot URL enumeration ---"
for u in $(grep -oE '(src|href)="[^"]*"' "$SLOT" | sed 's/^[a-z]*="//; s/"$//' | sort -u); do
  case "$u" in *'${'*) echo "DYNAMIC $u (runtime blob URL, not a file path)";; *) if [ -e "$LAUNCH/site/$u" ]; then echo "PRESENT $u"; else echo "MISSING $u"; fi;; esac
done
for kv in packageUrl fullUrl; do
  v=$(grep -o "\"$kv\": \"[^\"]*\"" "$SLOT" | sed 's/.*: "//; s/"$//')
  if [ -e "$LAUNCH/site/$v" ]; then echo "PRESENT $kv=$v"; else echo "MISSING $kv=$v"; fi
done
echo "--- slot key hashes ---"
sha256sum "$LAUNCH/site/index.html" "$LAUNCH/site/nova-fox-full.html" "$LAUNCH/site/assets/1361/nova-fox.phext.gz" "$LAUNCH/site/assets/1361/manifest.json" "$LAUNCH/site/assets/cover.jpg"
echo "assets_1361_files=$(find "$LAUNCH/site/assets/1361" -type f | wc -l) slot_files_total=$(find "$LAUNCH/site" -type f | wc -l)"
echo "--- webroot AFTER (must be unchanged) ---"
sha256sum /sites/web/fox.phext.io/index.html; ls /sites/web/fox.phext.io/assets/
echo "=== APPLY DONE ==="
