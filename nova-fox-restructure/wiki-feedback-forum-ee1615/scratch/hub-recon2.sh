#!/bin/bash
set -u
OUT=~/recon-ee1615-out2.txt
exec > "$OUT" 2>&1
cd ~/wiki-repair-app
echo "=== Set-Cookie across src/ ==="
grep -rn "Set-Cookie" src/ | head -n 120
echo "=== set-cookie helpers / cookie write ==="
grep -rn -E "set_cookie|SetCookie|cookie.*Path=/|phext_session=" src/ --include='*.rs' | grep -v "phext_edit.rs" | head -n 120
grep -rn -E "fn .*session|read_session|fn session" src/oauth.rs src/gate.rs src/*.rs 2>/dev/null | head -n 80
ls src/
echo "=== Cookie header parsing ==="
grep -rn -E '"cookie"|Cookie' src/oauth.rs 2>/dev/null | head -n 60
grep -rn "headers.get(\"cookie\")\|get(\"cookie\")" src/bin/phext_edit.rs | head -n 40
echo "=== wikibox ls ==="
ls -la ~/wikibox-repo/nova-fox/
echo "=== service file on hub wikibox ==="
cat ~/wikibox-repo/nova-fox/nova-fox-wiki.service 2>/dev/null
echo "=== DONE ==="
