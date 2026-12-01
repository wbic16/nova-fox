#!/bin/bash
set +e
echo "--- touchSnap case-insensitive ---"
grep -in "touchsnap" /tmp/nf1399-console.txt | head -20; echo "count_i:$(grep -ic touchsnap /tmp/nf1399-console.txt)"
echo "--- snap ---"
grep -n "snap" /tmp/nf1399-console.txt | head -20
echo "--- cross / attempt / riftArmed / touchRift ---"
grep -n -i "attempt\|riftArmed\|touchRift\|crossing" /tmp/nf1399-console.txt | head -40
echo "--- lines 165-185 ---"
sed -n '165,185p' /tmp/nf1399-console.txt
echo "--- cdp source touchSnap defs in demo79 ---"
grep -n "touchSnap\|touchRiftArmed" ~/nf-repo/builds/demo79/cdp_test3.mjs | head -40
