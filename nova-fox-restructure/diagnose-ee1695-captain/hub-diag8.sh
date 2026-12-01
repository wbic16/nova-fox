#!/bin/bash
set +e
cd ~/nf-repo || exit 1
git show 7a64ec35f50cedcd3a82d8d19df133babc748cfa:builds/demo158/world.js > /tmp/w158.js 2>/tmp/w158.err; echo "w158: $(wc -l < /tmp/w158.js) lines err=$(cat /tmp/w158.err)"
git show dfe186cfac623f44902264534f8c03307f46b0a7:builds/demo159/world.js > /tmp/w159.js 2>/dev/null; echo "w159: $(wc -l < /tmp/w159.js) lines"
git show 7a64ec35f50cedcd3a82d8d19df133babc748cfa:builds/demo158/game3.js > /tmp/g158.js 2>/dev/null; echo "g158: $(wc -l < /tmp/g158.js) lines"
git show dfe186cfac623f44902264534f8c03307f46b0a7:builds/demo159/game3.js > /tmp/g159.js 2>/dev/null; echo "g159: $(wc -l < /tmp/g159.js) lines"
echo "=== world.js 158->159 diff hunk headers ==="
diff -u /tmp/w158.js /tmp/w159.js | grep "^@@" 
echo "=== world.js diff line counts ==="
diff /tmp/w158.js /tmp/w159.js | grep -c "^<"
diff /tmp/w158.js /tmp/w159.js | grep -c "^>"
echo "=== game3.js 158->159 diff hunk headers ==="
diff -u /tmp/g158.js /tmp/g159.js | grep "^@@"
echo "=== DIAG8 DONE ==="
