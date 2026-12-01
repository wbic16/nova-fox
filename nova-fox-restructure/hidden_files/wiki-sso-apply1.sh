#!/bin/bash
# Branch + apply the core SSO wiring edits.
set -eu
cd ~/phext-lattice-reader
git checkout -b emise/sso-signin
python3 /home/wbic16/wiki-sso-edit.py
git diff --stat
