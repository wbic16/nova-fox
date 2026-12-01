#!/bin/sh
set -u
cd "$HOME/nova-phox/collectibles-import" || exit 1
export SQ_BASE_URL="http://127.0.0.1:18941"
export SQ_KEY_FILE="$HOME/nova-phox/sq-key.txt"
S="--design ./COLLECTIBLES-DESIGN.md --census-dir ./sources/census --points ./sources/points.json --people-dir ./sources/people --derivation ./sources/DERIVATION.md"
python3 import_collectibles_registry_v2.py $S > run1-v2.txt 2>&1
echo "run1-exit=$?"
python3 import_collectibles_registry_v2.py $S > run2-v2.txt 2>&1
echo "run2-exit=$?"
python3 import_collectibles_registry_v2.py $S --verify-only > verify-v2.txt 2>&1
echo "verify-exit=$?"
echo "=== run1 summary ==="; grep -E "^(import-ee|roster|summary|manifest-)" run1-v2.txt
echo "=== run2 summary ==="; grep -E "^(import-ee|roster|summary|manifest-)" run2-v2.txt
echo "=== run2 written count ==="; grep -c "^written|" run2-v2.txt || true
echo "=== run1 written count ==="; grep -c "^written|" run1-v2.txt || true
echo "=== verify tail ==="; tail -6 verify-v2.txt
