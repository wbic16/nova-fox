#!/bin/bash
A=~/nf-env/areas/demo33/engine/integration
grep -n 'one strike edits\|strikeMonster' $A/test3.mjs | head -20
sed -n '95,150p' $A/test3.mjs
