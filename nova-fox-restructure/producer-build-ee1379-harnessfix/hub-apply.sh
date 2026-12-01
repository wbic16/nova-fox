#!/bin/bash
set +e
python3 /tmp/nf1379-fix.py; echo "py_exit=$?"
cd ~/nf-harnessfix || exit 1
git diff --stat
echo "--- diff ---"; git diff builds/demo73/cdp_test3.mjs | head -120
echo "--- hashes ---"; sha256sum builds/demo73/cdp_test3.mjs builds/demo73/world.js builds/demo73/game3.js
cd ~/nf-repo && sha256sum builds/demo73/world.js builds/demo73/game3.js
