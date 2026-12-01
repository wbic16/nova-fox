#!/bin/bash
# Runs ON the hub: pull live books, build content, merge. EE 1616.
set -eu
A=wbic16@100.78.221.38
scp -o BatchMode=yes -o ConnectTimeout=20 $A:/home/wbic16/nova-fox-wiki/data/wiki.phext ~/wiki-live-ee1616.phext
scp -o BatchMode=yes -o ConnectTimeout=20 $A:/home/wbic16/nova-fox-wiki/data/feedback.phext ~/feedback-live-ee1616.phext
mkdir -p ~/nova-fox-wiki-build-ee1616
python3 ~/wikibox-repo/nova-fox/build-wiki.py 1616 ~/nova-fox-wiki-build-ee1616
python3 ~/hub-merge-ee1616.py
