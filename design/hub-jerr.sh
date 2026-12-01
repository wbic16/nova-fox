#!/bin/bash
sudo journalctl -u jenkins --since '5 minutes ago' --no-pager 2>/dev/null | grep -A22 'Failed to run script file:/var/lib/jenkins/init.groovy.d/11' | head -28
