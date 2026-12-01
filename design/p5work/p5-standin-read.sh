#!/bin/bash
sudo -n ss -ltnp 2>/dev/null | grep -E "127\.0\.0\.[0-9]+:443" || ss -ltn | grep ":443"
ps aux | grep -iE "https|standin|serve" | grep -v grep | head -8
ls /home/wbic16/msg-probe/
