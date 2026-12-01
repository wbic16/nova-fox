#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
python3 - <<'EOF'
from pathlib import Path
p = Path("cdp_scheme_test.mjs"); s = p.read_text()
old = '''  check("the move panel's letters are the AWEF letters",
    (await evalJs("document.getElementById('guide-lines').textContent")).includes("A W E F"));'''
new = '''  // Amended in the everything ship (EE ~991): the panel's words are
  // Joy's inscribed N-03 AWEF text (demo22), which names the layout in
  // words ("F walks forwards, A walks backwards...") rather than the
  // letter row demo19's draft pinned. Intent unchanged: the panel
  // follows the resolved scheme.
  check("the move panel's letters are the AWEF letters",
    (await evalJs("document.getElementById('guide-lines').textContent")).includes("F walks forwards"));'''
assert s.count(old) == 1
p.write_text(s.replace(old, new, 1)); print("scheme check amended to Joy's inscribed AWEF text")
EOF
node --check cdp_scheme_test.mjs && echo SYNTAX-OK
