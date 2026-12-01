#!/bin/bash
set +e
cd ~/workspace/nova-fox-restructure/harvest-ee1442
declare -A C=( [ideas]=1.1.1/1.1.7/1.1.1 [board]=1.1.1/1.1.2/1.1.1 [purchase]=1.1.1/1.1.3/1.1.1 [ledger]=1.1.1/1.1.4/1.1.1 )
for k in ideas board purchase ledger; do
  coord=${C[$k]}
  code=$(curl -s -w '%{http_code}' -o gw-$k.txt "https://phext.tech/api/v2/select?p=nova-phox-world&c=$coord")
  echo "$k coord=$coord http=$code bytes=$(wc -c < gw-$k.txt) lines=$(wc -l < gw-$k.txt) sha256=$(sha256sum gw-$k.txt | cut -d' ' -f1) IDEA_lines=$(grep -c '^IDEA|' gw-$k.txt)"
done
for k in ideas board purchase ledger; do
  if [ -f ../harvest-ee1430/gw-$k.txt ]; then diff -q gw-$k.txt ../harvest-ee1430/gw-$k.txt > gw-$k.diff.txt 2>&1; echo "$k diff_exit=$? diff_bytes=$(wc -c < gw-$k.diff.txt)"; cat gw-$k.diff.txt; else echo "$k no prior file" > gw-$k.diff.txt; fi
done
