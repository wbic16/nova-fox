CHROME_BIN=$(find /home/wbic16/.cache/ms-playwright -maxdepth 4 -name chrome -type f 2>/dev/null | sort | tail -n 1)
D=~/nf-env/areas/t3lite/builds/demo57
cp /tmp/segbisect.html "$D/segbisect.html"; cp /tmp/segbisect.mjs /tmp/segbisect-run.mjs
cd "$D" && (python3 -m http.server 8496 --bind 127.0.0.1 >/tmp/sb-http.log 2>&1 & echo $! > /tmp/sb-http.pid)
sleep 1
NF_CHROME="$CHROME_BIN" NF_PORT=9445 timeout 240 node /tmp/segbisect-run.mjs
kill $(cat /tmp/sb-http.pid) 2>/dev/null; rm -f "$D/segbisect.html"
