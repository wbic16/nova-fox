#!/bin/bash
set -u
cd ~/wiki-repair-app || exit 1
F=src/bin/phext_edit.rs
echo "########## AppState (255,330) ##########"
sed -n '255,330p' $F
echo "########## ReaderView (1539,1560) ##########"
sed -n '1539,1560p' $F
echo "########## reader_page form injection (1640,1700) ##########"
sed -n '1640,1700p' $F
echo "########## reader_view (2100,2150) ##########"
sed -n '2100,2150p' $F
