#!/bin/bash
cd /home/wbic16
nohup node /home/wbic16/touch2.mjs > /home/wbic16/nf-mobile-diag/touch2.log 2>&1 &
echo started $!
