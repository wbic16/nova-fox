uptime; df -h /tmp | tail -1; du -sh /tmp/novafox* /tmp/nfdiag* 2>/dev/null | tail -3
CHROME_BIN=$(find /home/wbic16/.cache/ms-playwright -maxdepth 4 -name chrome -type f 2>/dev/null | sort | tail -n 1)
echo "playwright chrome: $CHROME_BIN"; ls -la /opt/meta-chromium/chrome 2>/dev/null || echo "no meta-chromium"
D=~/nf-env/areas/t3lite/builds
NF_CHROME="$CHROME_BIN" NF_PORT=9441 NF_URL="file://$D/demo55/index.html" timeout 150 node /tmp/boot-diag.mjs
