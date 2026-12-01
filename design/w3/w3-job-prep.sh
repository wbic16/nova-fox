#!/bin/bash
# W-3 Jenkins prep: a FRESH world for the hub SQ, the W-3 gateway
# instance restarted onto it, TEST fixtures issued (w3-setup.py),
# and the fox.phext.io stand-in serving the w3keys tree.
set -e
pkill -f "sq host 18951" 2>/dev/null; sleep 1
rm -rf ~/w3-gw/world; mkdir -p ~/w3-gw/world; printf '' > ~/w3-gw/world/nova-phox-world.phext
export PATH="$HOME/.cargo/bin:$PATH"
cd ~/w3-gw/world && nohup sq host 18951 > ~/w3-gw/sq.log 2>&1 &
sleep 3
bash /tmp/w3-gw-start.sh
python3 ~/w3-setup.py
sudo -n pkill -f w3-serve.py 2>/dev/null; sleep 1
sudo -n setsid nohup python3 /home/wbic16/w3-serve.py > /home/wbic16/w3-serve.log 2>&1 < /dev/null &
sleep 2
curl -sk --resolve fox.phext.io:443:127.0.0.11 https://fox.phext.io/index.html -o /dev/null -w "stand-in: %{http_code} %{size_download} bytes\n"
curl -s http://127.0.0.1:18952/api/v2/health
echo
echo "prep done"
