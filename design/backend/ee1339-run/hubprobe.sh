#!/bin/bash
scp -o BatchMode=yes /tmp/collect_probe.py wbic16@100.78.221.38:/home/wbic16/nova-phox/collect_probe.py
ssh -o BatchMode=yes wbic16@100.78.221.38 'python3 ~/nova-phox/collect_probe.py'
