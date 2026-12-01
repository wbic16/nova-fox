#!/bin/bash
sudo -n pkill -f msg-serve.py 2>/dev/null; sleep 1
ss -tln | grep '127.0.0.1:443' || echo "stand-in server stopped"
shred -u ~/msg-probe/token.txt 2>/dev/null || rm -f ~/msg-probe/token.txt
ls ~/msg-probe/
ssh -o BatchMode=yes wbic16@100.78.221.38 'rm -f /home/wbic16/msg-mint.py && echo "mint script removed from awsbox"'
fuser 9418/tcp 9425/tcp 2>/dev/null || echo "probe CDP ports free"
