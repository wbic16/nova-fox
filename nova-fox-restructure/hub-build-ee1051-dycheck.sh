#!/bin/bash
grep -n 'slopeDy\|slopeRise\|height gate met' /home/wbic16/nf-repo/builds/demo36/cdp_test3.mjs
node -e 'const s="PASS crossed to Ashfall Haven in 0.9s up a 3.00-block rise; closest approach 1.792, |dy| there 1.01."; const m=s.match(/\|dy\| there ([\d.]+)/); console.log("match:", JSON.stringify(m));'
