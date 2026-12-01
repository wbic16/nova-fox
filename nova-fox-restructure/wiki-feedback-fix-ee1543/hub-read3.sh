#!/bin/bash
set -u
cd ~/wiki-repair-app || exit 1
F=src/bin/phext_edit.rs
echo "== reader_view call sites =="
grep -n "reader_view(" $F
echo "== append_feedback_note call sites =="
grep -n "append_feedback_note(" $F
echo "== ReaderView derive =="
sed -n '1535,1548p' $F
echo "########## test at 12960 ##########"
sed -n '12960,13070p' $F
echo "########## test at 15407 ##########"
sed -n '15407,15560p' $F
