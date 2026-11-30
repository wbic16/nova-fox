#!/bin/bash
ssh -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 'cat > /tmp/gw-recon5.sh' < /tmp/inner-recon5.sh
ssh -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 'bash /tmp/gw-recon5.sh'
