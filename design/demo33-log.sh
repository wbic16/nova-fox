#!/bin/bash
# usage: demo33-log.sh <job> <buildno>
sudo cat /var/lib/jenkins/jobs/$1/builds/$2/log 2>/dev/null | grep -v '^$' | tail -60
