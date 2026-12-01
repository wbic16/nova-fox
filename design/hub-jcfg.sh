#!/bin/bash
sudo head -6 /var/lib/jenkins/jobs/nova-fox-e2e/config.xml
grep -n 'createProject' /var/lib/jenkins/init.groovy.d/10-exo-jobs.groovy /var/lib/jenkins/init.groovy.d/08-phcc-jobs.groovy | head -4
