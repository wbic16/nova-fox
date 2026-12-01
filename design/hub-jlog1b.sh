#!/bin/bash
LOG=/var/lib/jenkins/jobs/nova-fox-e2e/builds/1/log
sudo wc -l $LOG
sudo sed -n '1,40p' $LOG
echo '.....'
sudo tail -15 $LOG
