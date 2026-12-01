#!/bin/bash
head -20 /home/wbic16/p2-serve.py
grep -h "127\.0\.0\." /home/wbic16/p4-serve.py /home/wbic16/s2-serve.py /home/wbic16/msg-serve.py 2>/dev/null | grep -o "127\.0\.0\.[0-9]*" | sort -u
sudo -n ss -ltnp 2>/dev/null | grep -oE "127\.0\.0\.[0-9]+:443" | sort -u
