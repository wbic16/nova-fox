#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
python3 - <<'EOF'
from pathlib import Path

# --- build3.py: hook the banter takes (banter-NN.mp3 -> JOY-0NN) ---
p = Path("build3.py"); s = p.read_text()
old = '''def beat_id_for(stem):
    if stem.startswith("n-"):
        return "N-" + stem[2:].upper()
    if stem.startswith("beat-"):
        return "BEAT-" + stem[5:]
    return None'''
new = '''def beat_id_for(stem):
    if stem.startswith("n-"):
        return "N-" + stem[2:].upper()
    if stem.startswith("beat-"):
        return "BEAT-" + stem[5:]
    if stem.startswith("banter-"):
        # Joy's banter takes attach to demo17's line IDs (JOY-001..):
        # the audio hook merged in the everything ship (EE 985+).
        return "JOY-" + stem[7:].zfill(3)
    return None'''
assert s.count(old) == 1; s = s.replace(old, new, 1)
old2 = '''    assert sorted(audio) == sorted(EXPECTED_BEATS), \\
        f"embedded beats differ from the script's 25: {sorted(audio)}"'''
new2 = '''    assert sorted(k for k in audio if not k.startswith("JOY-")) == sorted(EXPECTED_BEATS), \\
        f"embedded beats differ from the script's 25: {sorted(audio)}"'''
assert s.count(old2) == 1; s = s.replace(old2, new2, 1)
old3 = '''            carried.append(mp3.name)  # banter takes: carried, unhooked'''
new3 = '''            carried.append(mp3.name)  # unrecognized stem: carried, unhooked'''
assert s.count(old3) == 1; s = s.replace(old3, new3, 1)
old4 = '''      f"{len(carried)} banter takes carried unhooked: {carried}")'''
new4 = '''      f"{sum(1 for k in audio if k.startswith('JOY-'))} banter takes hooked as JOY-###, "
      f"{len(carried)} unrecognized carried unhooked: {carried}")'''
assert s.count(old4) == 1; s = s.replace(old4, new4, 1)
p.write_text(s); print("build3.py: banter takes hook as JOY-###")

# --- test3.mjs: banter import opening + narration check contract ---
p = Path("test3.mjs"); s = p.read_text()
anchor = '  BANTER_LINES, BANTER_BY_N, BANTER_TUNABLES,'
if 'import {\n  BANTER_LINES' not in s:
    assert s.count(anchor) == 1
    s = s.replace(anchor, 'import {\n' + anchor, 1)
    print("test3.mjs: banter import opening restored")
old5 = '''  check("narration: no banter take is embedded (carried, unhooked)",
    !html.includes('"banter-'));'''
new5 = '''  check("narration: the banter takes are embedded under their JOY-### line IDs (demo17 hook)",
    html.includes('"JOY-001"') && html.includes('"JOY-081"'));'''
if old5 in s:
    s = s.replace(old5, new5, 1); print("test3.mjs: narration banter check amended to the hooked contract")
p.write_text(s)
EOF
for f in game3.js test3.mjs cdp_test3.mjs banter.js; do node --check $f || echo "SYNTAX FAIL: $f"; done
python3 -m py_compile build3.py && echo PY-OK
python3 build3.py
node test3.mjs 2>&1 | tail -1
node test3.mjs 2>&1 | grep '^FAIL' | head -8
