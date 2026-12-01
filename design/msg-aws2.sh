#!/bin/bash
ssh -o BatchMode=yes wbic16@100.78.221.38 'grep -n "def \|SECRET\|secret\|sign\|token" /home/wbic16/nova-phox/gateway.py | head -50'
