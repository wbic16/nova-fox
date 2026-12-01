#!/bin/bash
set +e
echo "=== RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "--- hub nf-gfix ---"
cd ~/nf-gfix 2>/dev/null && { echo "head=$(git rev-parse HEAD) branch=$(git branch --show-current)"; git status --porcelain | head; git ls-remote origin exo; }
echo "--- pristine candidate dirs ---"
ls -d ~/nf-stage72-pristine 2>/dev/null || echo "no nf-stage72-pristine yet"
echo "--- cover reference in demo72 built files (nf-gfix tree) ---"
grep -o "assets/cover.jpg" ~/nf-gfix/builds/demo72/index.html | head -1
grep -c "cover.jpg" ~/nf-gfix/builds/demo72/index.html ~/nf-gfix/builds/demo72/lite.html
grep -o "[\"'][^\"']*cover\.jpg[\"']" ~/nf-gfix/builds/demo72/index.html | sort -u | head
grep -o "[\"'][^\"']*cover\.jpg[\"']" ~/nf-gfix/builds/demo72/lite.html | sort -u | head
echo "=== AWSBOX RECON ==="
cat > /tmp/awsbox-recon72b.sh <<'AWSEOF'
#!/bin/bash
set +e
echo "awsbox_now=$(date -Is)"
echo "--- launch dir ---"
ls -la ~/fox-phext-launch/
echo "--- backups present ---"
ls -d ~/fox-phext-launch/site.bak-* 2>/dev/null
for d in ~/fox-phext-launch/site.bak-*; do [ -d "$d" ] && echo "$d files=$(find "$d" -type f | wc -l)"; done
echo "--- slot top ---"
ls -la ~/fox-phext-launch/site/
echo "slot_file_count=$(find ~/fox-phext-launch/site -type f | wc -l)"
echo "slot_root_cover:"; ls -la ~/fox-phext-launch/site/cover.jpg 2>&1; sha256sum ~/fox-phext-launch/site/cover.jpg 2>/dev/null
echo "slot_assets_cover:"; ls -la ~/fox-phext-launch/site/assets/cover.jpg 2>&1; sha256sum ~/fox-phext-launch/site/assets/cover.jpg 2>/dev/null
echo "slot_assets_dirs:"; ls ~/fox-phext-launch/site/assets/
echo "assets_1306_count=$(find ~/fox-phext-launch/site/assets/1306 -type f 2>/dev/null | wc -l)"
echo "assets_1319_count=$(find ~/fox-phext-launch/site/assets/1319 -type f 2>/dev/null | wc -l)"
echo "--- slot hashes ---"
sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html
grep -o 'NF_SHIP_EE:[0-9]*' ~/fox-phext-launch/site/index.html | sort | uniq -c
grep -o 'NF_SHIP_EE:[0-9]*' ~/fox-phext-launch/site/nova-fox-full.html | sort | uniq -c
grep -o '<title>[^<]*</title>' ~/fox-phext-launch/site/nova-fox-full.html | head -1
echo "--- webroot probe (read-only, local files if visible) ---"
ls /var/www 2>/dev/null; ls ~/fox-phext-launch/ 2>/dev/null
AWSEOF
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'bash -s' < /tmp/awsbox-recon72b.sh 2>&1
echo "awsbox_exit=$?"
echo "--- webroot via https (hub-side curl, read-only) ---"
curl -s --max-time 20 https://fox.phext.io/ -o /tmp/foxwebroot.html; echo "curl_exit=$? size=$(stat -c %s /tmp/foxwebroot.html 2>/dev/null)"
grep -o 'NF_SHIP_EE:[0-9]*' /tmp/foxwebroot.html 2>/dev/null | sort | uniq -c
sha256sum /tmp/foxwebroot.html 2>/dev/null
echo "=== DONE RECON ==="
