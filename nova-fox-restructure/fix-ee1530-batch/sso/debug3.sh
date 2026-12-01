#!/bin/bash
cat /tmp/mock.log
ls ~/nf-ee1522/builds/demo101/index.html
pkill -f mock_gateway.py; sleep 1
nohup python3 ~/mock_gateway.py > /tmp/mock.log 2>&1 &
sleep 1
cat /tmp/mock.log
curl -s -o /dev/null -w 'game %{http_code} %{size_download}\n' http://127.0.0.1:8944/game/index.html
curl -sI 'http://127.0.0.1:8944/api/game-login?back=x' | head -3
