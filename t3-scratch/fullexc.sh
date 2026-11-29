CHROME_BIN=$(find /home/wbic16/.cache/ms-playwright -maxdepth 4 -name chrome -type f 2>/dev/null | sort | tail -n 1)
D=~/nf-env/areas/t3lite/builds/demo57
cp /tmp/selfwrite.html "$D/selfwrite.html"
cd "$D" && (python3 -m http.server 8497 --bind 127.0.0.1 >/tmp/fe-http.log 2>&1 & echo $! > /tmp/fe-http.pid)
sleep 1
NF_CHROME="$CHROME_BIN" NF_PORT=9447 timeout 60 node /tmp/fullexc.mjs
kill $(cat /tmp/fe-http.pid) 2>/dev/null; rm -f "$D/selfwrite.html"
