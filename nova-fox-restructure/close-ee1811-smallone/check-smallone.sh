#!/bin/bash
cd ~/nf-repo
STAMP=24dca1131a9d5bd3e2c20f4f1baca209def8ec7a
echo "check_smallone_colon=$(git show $STAMP:builds/demo180/test3.mjs | grep -o 'check("smallone:' | wc -l)"
echo "check_single_smallone=$(git show $STAMP:builds/demo180/test3.mjs | grep -o "check('smallone:" | wc -l)"
echo "total_check_smallone_variants=$(git show $STAMP:builds/demo180/test3.mjs | grep -E 'check\(.smallone:' | wc -l)"
git show $STAMP:builds/demo180/test3.mjs | grep -n 'smallone: {'
echo "non_check_smallone_colon_lines:"
git show $STAMP:builds/demo180/test3.mjs | grep -n 'smallone:' | grep -v 'check("smallone:'
