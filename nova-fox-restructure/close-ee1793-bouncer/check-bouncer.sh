#!/bin/bash
cd ~/nf-repo
STAMP=e3e9c39227dff607d647d8ead59eddb3ef031f08
echo "check_bouncer_colon=$(git show $STAMP:builds/demo178/test3.mjs | grep -o 'check("bouncer:' | wc -l)"
echo "check_single_bouncer=$(git show $STAMP:builds/demo178/test3.mjs | grep -o "check('bouncer:" | wc -l)"
echo "total_check_bouncer_variants=$(git show $STAMP:builds/demo178/test3.mjs | grep -E 'check\(.bouncer:' | wc -l)"
git show $STAMP:builds/demo178/test3.mjs | grep -n 'bouncer: {' 
echo "non_check_bouncer_colon_lines:"
git show $STAMP:builds/demo178/test3.mjs | grep -n 'bouncer:' | grep -v 'check("bouncer:'
