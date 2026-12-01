#!/bin/bash
# Runs ON the hub: pull live books, build content, merge. EE 1543.
set -eu
A=wbic16@100.78.221.38
scp -o BatchMode=yes -o ConnectTimeout=20 $A:/home/wbic16/nova-fox-wiki/data/wiki.phext ~/wiki-live-ee1543.phext
scp -o BatchMode=yes -o ConnectTimeout=20 $A:/home/wbic16/nova-fox-wiki/data/feedback.phext ~/feedback-live-ee1543.phext
mkdir -p ~/nova-fox-wiki-build-ee1543
python3 ~/wikibox-repo/nova-fox/build-wiki.py 1543 ~/nova-fox-wiki-build-ee1543
python3 ~/hub-merge-ee1543.py
