#!/bin/bash
python3 /home/wbic16/p5-jenkins-500.py 2>&1 | grep -oE "(ConversionException|Exception[^<]{0,200}|error[^<]{0,160})" | head -8
