#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo37 || exit 99
grep -n 'FORM_EXAMPLES\|FORM_EXAMPLE_MIXED' forms.js
sed -n '620,730p' forms.js
echo "COUNTS"
grep -c 'check("form' test3.mjs
grep -c 'check(`form' test3.mjs
