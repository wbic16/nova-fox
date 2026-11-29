CHROME_BIN=$(find /home/wbic16/.cache/ms-playwright -maxdepth 4 -name chrome -type f 2>/dev/null | sort | tail -n 1)
D=~/nf-env/areas/t3lite/builds/demo57
cp /tmp/segbisect.html "$D/segbisect.html"
cd "$D" && (python3 -m http.server 8496 --bind 127.0.0.1 >/tmp/sb2-http.log 2>&1 & echo $! > /tmp/sb2-http.pid)
sleep 1
# find the three.js source file the build transforms
ls "$D" | grep -i three
NF_CHROME="$CHROME_BIN" NF_PORT=9446 NF_THREE="$D/three.module.js" timeout 300 node /tmp/segbisect2.mjs
kill $(cat /tmp/sb2-http.pid) 2>/dev/null; rm -f "$D/segbisect.html"
