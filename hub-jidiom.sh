#!/bin/bash
sudo grep -n 'createProject\|findDescriptor\|getDescriptor\|WorkflowJob' /var/lib/jenkins/init.groovy.d/10-exo-jobs.groovy | head -8
sudo grep -n 'createProject\|findDescriptor\|getDescriptor' /var/lib/jenkins/init.groovy.d/08-phcc-jobs.groovy | head -4
