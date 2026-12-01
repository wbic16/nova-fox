#!/bin/bash
set -u
echo '--- chrome on hub? ---'
which chromium chromium-browser google-chrome google-chrome-stable 2>/dev/null
ls /opt/meta-chromium/ 2>/dev/null | head -3
ls /usr/lib/chromium* 2>/dev/null | head -3
find / -maxdepth 4 -name 'chrome' -type f 2>/dev/null | grep -v proc | head -5
echo '--- serve demo146 ---'
cd ~/nf-audio-wt/builds/demo146 || exit 10
nohup python3 -m http.server 18971 --bind 0.0.0.0 > /tmp/http146.log 2>&1 &
sleep 1
curl -s -o /dev/null -w 'index: %{http_code} %{size_download}B\n' http://127.0.0.1:18971/index.html
curl -s -o /dev/null -w 'char asset: %{http_code} %{size_download}B\n' http://127.0.0.1:18971/assets/1630/character/fox-motif.ogg
curl -s -o /dev/null -w 'lite pkg: %{http_code} %{size_download}B\n' http://127.0.0.1:18971/assets/1630/nova-fox.phext.gz
