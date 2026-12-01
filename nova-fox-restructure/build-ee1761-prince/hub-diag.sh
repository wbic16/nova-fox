#!/bin/bash
cd ~/nf-build-ee1761/builds/demo173 || exit 9
grep -n 'THE BRACEHOLD: its own pace' world.js
sed -n '3240,3280p' world.js
grep -n 'export function braceholdSteps' world.js
