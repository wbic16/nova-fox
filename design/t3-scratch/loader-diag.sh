CHROME_BIN=$(find /home/wbic16/.cache/ms-playwright -maxdepth 4 -name chrome -type f 2>/dev/null | sort | tail -n 1)
D=~/nf-env/areas/t3lite/builds/demo57
cd "$D" && (python3 -m http.server 8493 --bind 127.0.0.1 >/tmp/ldiag-http.log 2>&1 & echo $! > /tmp/ldiag-http.pid)
sleep 1
cp ~/workspace/nova-fox/t3-scratch/loader-diag.mjs /tmp/loader-diag.mjs 2>/dev/null || true
NF_CHROME="$CHROME_BIN" NF_PORT=9442 NF_URL=http://127.0.0.1:8493/lite.html timeout 90 node /tmp/loader-diag.mjs
kill $(cat /tmp/ldiag-http.pid) 2>/dev/null
