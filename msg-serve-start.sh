#!/bin/bash
chmod 640 ~/msg-probe/token.txt
sudo -n pkill -f msg-serve.py 2>/dev/null; sleep 1
setsid sudo -n python3 /home/wbic16/msg-serve.py > /tmp/msg-serve.log 2>&1 < /dev/null &
sleep 2
curl -sk --resolve fox.phext.io:443:127.0.0.1 -o /dev/null -w 'local fox origin: %{http_code} %{size_download} bytes\n' --max-time 10 https://fox.phext.io/index.html
head -2 /tmp/msg-serve.log
