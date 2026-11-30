#!/bin/bash
# runs ON aletheia-core (the hub): deliver inner script to awsbox and run it
ssh -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 'cat > /tmp/gw-recon.sh' < /tmp/inner-recon.sh
ssh -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 'bash /tmp/gw-recon.sh'
