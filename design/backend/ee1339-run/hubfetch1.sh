#!/bin/bash
scp -o BatchMode=yes /tmp/hubfetch.sh wbic16@100.78.221.38:/tmp/hubfetch.sh
ssh -o BatchMode=yes wbic16@100.78.221.38 'bash /tmp/hubfetch.sh'
