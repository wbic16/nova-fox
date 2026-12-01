#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
# Point the intermediate build at repo-layout assets (old narration set);
# the narration merge replaces this section with demo22's Joy pointing.
python3 - <<'EOF'
from pathlib import Path
p = Path("build3.py"); s = p.read_text()
a = 'AUDIO_DIR = HERE.parent / "narration-audio"'
b = 'AUDIO_DIR = HERE.parent.parent / "audio" / "narration-audio"'
assert a in s; s = s.replace(a, b)
a2 = 'VIDEO_DIR = HERE.parent / "video"'
b2 = 'VIDEO_DIR = HERE.parent.parent / "media" / "video"'
assert a2 in s; s = s.replace(a2, b2)
p.write_text(s); print("paths repointed (repo layout, old set)")
EOF
python3 build3.py && sha256sum index.html && node test3.mjs 2>&1 | tail -1
