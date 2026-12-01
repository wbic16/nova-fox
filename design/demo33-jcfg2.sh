#!/bin/bash
# How did the demo32 trigger read the builders token? (structure only)
grep -n 'ldap-credentials' ~/hub-jenkins-demo32-trigger.sh | head -5
grep -n 'TOKEN\|token' ~/hub-jenkins-demo32-trigger.sh | sed 's/=.*/=.../' | head -10
