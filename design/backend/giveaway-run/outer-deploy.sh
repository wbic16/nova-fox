#!/bin/bash
# runs ON the hub: deliver gateway + deploy script to awsbox, run it
ssh -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 'cat > /tmp/gateway-new.py' < /tmp/gateway-new.py
ssh -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 'cat > /tmp/gw-deploy.sh' < /tmp/inner-deploy.sh
ssh -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 'bash /tmp/gw-deploy.sh'
