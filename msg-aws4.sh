#!/bin/bash
ssh -o BatchMode=yes wbic16@100.78.221.38 'grep -n "GAME_ORIGIN\s*=\|TOKEN_TTL\s*=" /home/wbic16/nova-phox/gateway.py; systemctl cat nova-phox-gateway 2>/dev/null | grep -i "NP_SECRET_FILE\|EnvironmentFile\|ExecStart" | head -5; ls /home/wbic16/nova-phox/'
