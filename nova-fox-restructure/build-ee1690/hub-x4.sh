#!/bin/bash
cd ~/nf-build-ee1690
python3 - <<'PY'
from pathlib import Path
s=Path("builds/demo159/test3.mjs").read_text(encoding="utf-8")
print("count plain:", s.count("WHISTLE_GAIN, whistleNoteHz, whistleGainAt,"))
print("count nl:", s.count("  WHISTLE_GAIN, whistleNoteHz, whistleGainAt,\n"))
i=s.find("WHISTLE_GAIN, whistleNoteHz")
print(repr(s[i-4:i+50]))
t=Path("/tmp/hub-edit-test-1690.py").read_text(encoding="utf-8")
j=t.find("WHISTLE_GAIN, whistleNoteHz")
print("script:", repr(t[j-4:j+50]))
PY
