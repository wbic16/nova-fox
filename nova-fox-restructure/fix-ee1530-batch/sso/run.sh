#!/bin/bash
pkill -f mock_gateway.py; sleep 1
nohup python3 ~/mock_gateway.py > /tmp/mock.log 2>&1 &
sleep 1
curl -s -o /dev/null -w 'mock game %{http_code}\n' http://127.0.0.1:18741/game/index.html
node ~/sso_probe.mjs 2>&1
pkill -f mock_gateway.py
