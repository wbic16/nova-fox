#!/bin/bash
# Start the p2fix stand-in server detached (root, like the other
# producers' stand-ins on 443); print the listener line.
if ss -tln | grep -q '127.0.0.7:443'; then
  echo "already listening on 127.0.0.7:443"
else
  sudo -n nohup python3 /home/wbic16/p2fix-serve.py > /home/wbic16/p2fix-serve.log 2>&1 &
  sleep 2
fi
ss -tln | grep '127.0.0.7:443' || { echo "FAILED to bind"; cat /home/wbic16/p2fix-serve.log; exit 1; }
