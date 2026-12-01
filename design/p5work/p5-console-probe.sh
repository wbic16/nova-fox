#!/bin/bash
python3 /home/wbic16/p5-console.py nova-fox-e2e-p5realms-probe | grep -v "^find:" | head -40
