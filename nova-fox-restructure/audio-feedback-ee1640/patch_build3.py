#!/usr/bin/env python3
# EE 1641 audio-feedback producer patch for build3.py (demo146).
import sys

p = "build3.py"
src = open(p, encoding="utf-8").read()

def rep(old, new, count=1, label=""):
    global src
    n = src.count(old)
    assert n == count, f"{label}: anchor found {n}x, expected {count}: {old[:80]!r}"
    src = src.replace(old, new)

CHAR_LEG = '''
# ---------- character audio (EE 1641, F-GAME-34..39) -----------------------
# The 18-sound character set lives in the repo at audio/character/
# (OGG listening copies + the set's MANIFEST.md of record). The
# build verifies every file's sha256 against the manifest and
# FAILS CLOSED on a missing set, a missing row, or a mismatch —
# a partial or drifted set is never baked as the real thing.
# Files ride to assets/<EE>/character/ beside the music loops;
# CHAR_AUDIO_MANIFEST is the game's surface for them.
CHAR_DIR = HERE.parent.parent / "audio" / "character"
CHAR_NAMES = ["fox-motif", "fox-hurt", "fox-step", "joy-motif", "joy-call", "joy-idle",
              "wisp-motif", "wisp-hurt", "wisp-idle", "glimmer-motif", "glimmer-hurt",
              "glimmer-call", "keeper-motif", "keeper-hurt", "keeper-call",
              "husk-motif", "husk-hurt", "husk-idle"]
char_js = "const CHAR_AUDIO_MANIFEST = null;\\n"
if not CHAR_DIR.is_dir():
    raise SystemExit(f"character audio: SOURCE SET MISSING at {CHAR_DIR} - build fails closed (F-GAME-34)")
_man_text = (CHAR_DIR / "MANIFEST.md").read_text(encoding="utf-8")
_expected = {}
for _line in _man_text.splitlines():
    _cells = [c.strip() for c in _line.strip().strip("|").split("|")]
    if len(_cells) >= 11 and _cells[0] in CHAR_NAMES:
        _expected[_cells[0]] = _cells[10].lower()
if len(_expected) != len(CHAR_NAMES):
    raise SystemExit(f"character audio: MANIFEST.md names {len(_expected)} of {len(CHAR_NAMES)} sounds - build fails closed")
_cdir = HERE / "assets" / EE / "character"
_cdir.mkdir(parents=True, exist_ok=True)
_centries = {}
for _name in CHAR_NAMES:
    _data = (CHAR_DIR / (_name + ".ogg")).read_bytes()
    _sha = hashlib.sha256(_data).hexdigest()
    if _sha != _expected[_name]:
        raise SystemExit(f"character audio: {_name}.ogg sha256 {_sha} != MANIFEST {_expected[_name]} - build fails closed")
    shutil.copyfile(CHAR_DIR / (_name + ".ogg"), _cdir / (_name + ".ogg"))
    _centries[_name] = {"bytes": len(_data), "sha256": _sha}
char_manifest = {"ee": EE, "base": f"assets/{EE}/character/", "files": _centries}
char_js = "const CHAR_AUDIO_MANIFEST = " + json.dumps(char_manifest) + ";\\n"
print(f"character: {len(_centries)} sounds -> assets/{EE}/character/ (sha256 verified vs MANIFEST.md)")
'''

rep('music_js = "const MUSIC_MANIFEST = " + json.dumps(music_manifest) + ";\\n"',
    'music_js = "const MUSIC_MANIFEST = " + json.dumps(music_manifest) + ";\\n"' + CHAR_LEG,
    label="char leg")

rep("""    "// ===== music core: bus, duck, state order, track map (source: music.js) =====",
    musiccore,""",
"""    "// ===== music core: bus, duck, state order, track map (source: music.js) =====",
    musiccore,
    "// ===== audio feedback profiles: hop, step, swing, hit, meet (source: audiofx.js) =====",
    re.sub(r"^export ", "", read("audiofx.js"), flags=re.M),""",
    label="audiofx part")

rep('    music_js + read("game3.js"),',
    '    music_js + char_js + read("game3.js"),',
    label="char_js into game part")

rep('"feedback", "shiplog", "mp", "music", "game"]',
    '"feedback", "shiplog", "mp", "music", "audiofx", "game"]',
    label="PART_NAMES gains audiofx")

open(p, "w", encoding="utf-8").write(src)
print("build3.py patched OK")
