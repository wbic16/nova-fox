#!/bin/bash
ssh -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 'cat > /tmp/gw-recon3.sh' < /tmp/inner-recon3.sh
ssh -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 'bash /tmp/gw-recon3.sh'
