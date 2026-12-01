#!/bin/bash
# Runs ON the hub: pull the live books from awsbox, run the merge.
set -eu
scp -o BatchMode=yes -o ConnectTimeout=20 wbic16@100.78.221.38:/home/wbic16/nova-fox-wiki/data/wiki.phext ~/wiki-live-ee1537.phext
scp -o BatchMode=yes -o ConnectTimeout=20 wbic16@100.78.221.38:/home/wbic16/nova-fox-wiki/data/feedback.phext ~/feedback-live-ee1537.phext
ls -la ~/wiki-live-ee1537.phext ~/feedback-live-ee1537.phext ~/nova-fox-wiki-build-ee1537/
python3 ~/hub-merge-books.py
