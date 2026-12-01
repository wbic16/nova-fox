#!/bin/bash
cd ~/nova-phox/collectibles-import 2>/dev/null || cd /home/wbic16/nova-phox/collectibles-import
for f in run1-v2.txt run2-v2.txt run3-v2.txt verify-v2.txt; do echo "=====FILE $f"; grep -E "^(import-ee|roster|realm|summary|manifest-|index-|records-verified|flagged|excluded|verify)" $f; done
