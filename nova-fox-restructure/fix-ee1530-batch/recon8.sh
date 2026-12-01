#!/bin/bash
cd ~/nf-ee1522/builds/demo101 || exit 1
grep -n "sword" test3.mjs
echo "=== page fonts ==="; grep -n "font-family\|Georgia\|font:" page3.html | head -40
echo "=== build3 asset handling ==="; grep -n "page3\|assets\|base64\|woff\|font\|index.html\|lite" build3.py | head -80
echo "=== test tail ==="; tail -60 test3.mjs
echo "=== check fn ==="; grep -n "function check\|let passed\|passed++\|FAIL" test3.mjs | head -20
sed -n '160,230p' test3.mjs
