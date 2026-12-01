#!/bin/bash
set +e
mkdir -p ~/nf-verify73
echo "setup ok: $(ls ~/nf-verify73 | wc -l) files"
# serve the STAMPED demo73 tree hub-side on 8973 (kill any prior)
pkill -f "http.server 8973" 2>/dev/null; sleep 1
cd ~/nf-ship73-stamp/builds/demo73 || exit 1
nohup python3 -m http.server 8973 --bind 127.0.0.1 > ~/nf-verify73/server.log 2>&1 &
sleep 2
curl -s -o /dev/null -w "server_http=%{http_code} bytes=%{size_download}\n" http://127.0.0.1:8973/index.html
curl -s http://127.0.0.1:8973/assets/1333/music/manifest.json | head -c 200; echo
node --version; ls -la ~/.cache/ms-playwright/ 2>/dev/null | head
