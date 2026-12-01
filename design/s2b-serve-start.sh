#!/bin/bash
set -eu
sudo -n pkill -f s2b-serve.py 2>/dev/null || true
sleep 1
sudo -n setsid nohup python3 /home/wbic16/s2b-serve.py > /home/wbic16/s2b-serve.log 2>&1 < /dev/null &
sleep 2
pgrep -af s2b-serve || true
curl -sk --resolve fox.phext.io:443:127.0.0.8 https://fox.phext.io/index.html -o /dev/null -w "stand-in: %{http_code} %{size_download} bytes\n"
