#!/bin/bash
set +e
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
git -C ~/nf-gfix ls-remote origin exo
cat > /tmp/awsbox-check72.sh <<'EOF'
#!/bin/bash
set +e
for f in ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; do
  echo "FILE $f"; sha256sum "$f"; stat -c '%s %y' "$f"
  grep -o 'NF_SHIP_EE:[0-9]*' "$f" | sort | uniq -c
  grep -o '<title>[^<]*</title>' "$f" | head -1
done
ls ~/fox-phext-launch/site/assets/ 2>&1
EOF
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'bash -s' < /tmp/awsbox-check72.sh 2>&1
echo "awsbox_exit=$?"
echo "=== DONE VERIFY-BLOCKED ==="
