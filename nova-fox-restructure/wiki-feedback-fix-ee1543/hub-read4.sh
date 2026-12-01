#!/bin/bash
set -u
cd ~/wikibox-repo || exit 1
F=nova-fox/build-wiki.py
echo "########## front page area (60,100) ##########"
sed -n '60,100p' $F
echo "########## FEEDBACK_PAGE (108,130) ##########"
sed -n '108,130p' $F
echo "########## FEEDBACK_BOOK_HOME (330,365) ##########"
sed -n '330,365p' $F
echo "########## builder usage / outputs ##########"
grep -n "__main__\|sys.argv\|def main\|out\b\|OUTPUT\|write" $F | head -20
sed -n '355,380p' $F
