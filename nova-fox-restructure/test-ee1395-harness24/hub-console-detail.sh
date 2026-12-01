#!/bin/bash
set +e
echo "--- lines 105-125 of console ---"
sed -n '105,125p' /tmp/nf1395-70-console.txt
echo "--- noises mentions ---"
grep -n "noises" /tmp/nf1395-70-console.txt
echo "--- src= mentions ---"
grep -n "src=" /tmp/nf1395-70-console.txt
echo "--- fight mentions ---"
grep -n "fight" /tmp/nf1395-70-console.txt
