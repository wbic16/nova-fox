#!/bin/bash
ssh -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 'cat > /tmp/gw-exercise.py' < /tmp/exercise.py
ssh -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 'cat > /tmp/gw-exercise.sh' < /tmp/inner-exercise.sh
ssh -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 'bash /tmp/gw-exercise.sh'
