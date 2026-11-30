#!/bin/bash
ssh -o BatchMode=yes wbic16@100.78.221.38 'sed -n "95,138p;190,232p" /home/wbic16/nova-phox/gateway.py'
