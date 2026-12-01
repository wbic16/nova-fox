#!/bin/bash
pkill -f mock_gateway.py; sleep 1
nohup python3 ~/mock_gateway.py > /tmp/mock.log 2>&1 &
sleep 1
curl -sI 'http://127.0.0.1:8932/api/game-login?back=http%3A%2F%2F127.0.0.1%3A8932%2Fgame%2Findex.html' | head -4
curl -s -o /dev/null -w 'game %{http_code} %{size_download}\n' http://127.0.0.1:8932/game/index.html
head -c 60 /tmp/sso-mock-token.txt; echo
