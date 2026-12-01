#!/usr/bin/env python3
"""MW-1 + MW-2 patches for builds/demo73 (hub-side). Fail-closed."""
import re, sys
from pathlib import Path

D = Path.home() / "nf-repo" / "builds" / "demo73"
SEC = Path("/tmp/music-section.js").read_text(encoding="utf-8")

def patch(path, subs):
    t = path.read_text(encoding="utf-8")
    for old, new in subs:
        assert t.count(old) == 1, f"{path.name}: anchor x{t.count(old)}: {old[:70]!r}"
        t = t.replace(old, new)
    path.write_text(t, encoding="utf-8")
    print(f"patched {path.name}: {len(subs)} subs")

# ---- game3.js ----
g = D / "game3.js"
t = g.read_text(encoding="utf-8")
assert "const music = {" not in t
anchor = "// ---------- narration audio (feedback #3) "
assert t.count(anchor) == 1
t = t.replace(anchor, SEC + anchor)
subs = [
    ("{ master: 0.9, narration: 1.0, renderScale: 1, viewDistance: 3 },",
     "{ master: 0.9, narration: 1.0, music: 1.0, renderScale: 1, viewDistance: 3 },"),
    ('  $("aud-narration").value = Math.round(SETTINGS.narration * 100);',
     '  $("aud-narration").value = Math.round(SETTINGS.narration * 100);\n'
     '  $("aud-music").value = Math.round(SETTINGS.music * 100);'),
    ("""$("aud-narration").addEventListener("input", (e) => {
  SETTINGS.narration = Number(e.target.value) / 100;
  saveSettings();
  applyNarrationVolume();
});""",
     """$("aud-narration").addEventListener("input", (e) => {
  SETTINGS.narration = Number(e.target.value) / 100;
  saveSettings();
  applyNarrationVolume();
});
$("aud-music").addEventListener("input", (e) => {
  SETTINGS.music = Number(e.target.value) / 100;
  saveSettings();
  applyMusicVolume();
});"""),
    ("  battleStep(now); // EE 1034 (item 3): the battle cues ride the frame",
     "  battleStep(now); // EE 1034 (item 3): the battle cues ride the frame\n"
     "  music.tick(); // MW-2: the music state machine rides the same frame"),
    ("  battleState: () => ({ on: battleOn,",
     "  musicState: () => musicState(),\n"
     "  battleState: () => ({ on: battleOn,"),
]
for old, new in subs:
    assert t.count(old) == 1, f"game3 anchor x{t.count(old)}: {old[:70]!r}"
    t = t.replace(old, new)
g.write_text(t, encoding="utf-8")
print("patched game3.js: section + 5 subs")

# ---- page3.html ----
patch(D / "page3.html", [
    ('  <div class="setrow"><span>Narration volume</span><input type="range" id="aud-narration" min="0" max="100" step="1"></div>',
     '  <div class="setrow"><span>Narration volume</span><input type="range" id="aud-narration" min="0" max="100" step="1"></div>\n'
     '  <div class="setrow"><span>Music volume</span><input type="range" id="aud-music" min="0" max="100" step="1"></div>'),
])

# ---- build3.py ----
b = D / "build3.py"
t = b.read_text(encoding="utf-8")
music_block = '''
# MW-1 (EE 1323 design section 1.4): the 12 re-tuned realm/state
# loops ship as OGG files under assets/<EE>/music/ with a sha256
# manifest, NOT embedded in the single file (the set would roughly
# double it). The source set lives at the repo root under
# audio/music/ (the narration sets' own neighbourhood). The baked
# MUSIC_MANIFEST const is the game's asset surface: base path, and
# per-track id / scope / bytes / sha256. A missing source set bakes
# a null manifest and the game stays silent — never a degraded or
# partial music set presented as the real thing.
MUSIC_DIR = HERE.parent.parent / "audio" / "music"
MUSIC_TRACKS = [
    ("01-nova-prime.ogg", "01-nova-prime", "realm:nova"),
    ("02-ashfall-haven.ogg", "02-ashfall-haven", "realm:ashfall"),
    ("03-ni-knight.ogg", "03-ni-knight", "realm:ni-knight"),
    ("04-logos-prime.ogg", "04-logos-prime", "realm:logos"),
    ("05-elven-path.ogg", "05-elven-path", "realm:elven"),
    ("06-orchid-flow.ogg", "06-orchid-flow", "realm:orchid"),
    ("07-halycon-vector.ogg", "07-halycon-vector", "realm:halycon"),
    ("08-delta-wood.ogg", "08-delta-wood", "realm:delta"),
    ("09-best-willow.ogg", "09-best-willow", "realm:willow"),
    ("10-plain-view.ogg", "10-plain-view", "realm:plain"),
    ("11-monster-fight.ogg", "11-monster-fight", "state:fight"),
    ("12-rift-traversal.ogg", "12-rift-traversal", "state:transit"),
]
music_files = {}
music_manifest = None
if MUSIC_DIR.is_dir():
    _mdir = HERE / "assets" / EE / "music"
    _mdir.mkdir(parents=True, exist_ok=True)
    _entries = []
    for _fname, _tid, _scope in MUSIC_TRACKS:
        _data = (MUSIC_DIR / _fname).read_bytes()
        _sha = hashlib.sha256(_data).hexdigest()
        shutil.copyfile(MUSIC_DIR / _fname, _mdir / _fname)
        _entries.append({"file": _fname, "id": _tid, "scope": _scope,
                         "bytes": len(_data), "sha256": _sha})
        music_files[_fname] = {"bytes": len(_data), "sha256": _sha}
    music_manifest = {"ee": EE, "base": f"assets/{EE}/music/",
                      "totalBytes": sum(e["bytes"] for e in _entries),
                      "tracks": _entries}
    (_mdir / "manifest.json").write_text(
        json.dumps(music_manifest, indent=1) + "\\n", encoding="utf-8")
    print(f"music: {len(_entries)} loops -> assets/{EE}/music/ "
          f"({music_manifest['totalBytes']} bytes, sha256 manifest)")
else:
    print("music: SOURCE SET MISSING at audio/music/ - "
          "MUSIC_MANIFEST bakes null, the realms stay silent")
music_js = "const MUSIC_MANIFEST = " + json.dumps(music_manifest) + ";\\n"

'''
anchor_b = "\n\ndef strip_full_line_comments(src):"
assert t.count(anchor_b) == 1
t = t.replace(anchor_b, music_block + "def strip_full_line_comments(src):")
old_game_part = '''    "// ===== game (source: game3.js) =====",
    read("game3.js"),'''
assert t.count(old_game_part) == 1
t = t.replace(old_game_part, '''    "// ===== game (source: game3.js) =====",
    music_js + read("game3.js"),''')
old_extra = '''    for extra in (_mp4, _poster):'''
assert t.count(old_extra) == 1
t = t.replace(old_extra, '''    for _mf, _mi in sorted(music_files.items()):
        man_files[f"music/{_mf}"] = _mi
    for extra in (_mp4, _poster):''')
b.write_text(t, encoding="utf-8")
print("patched build3.py: music block + game part + lite manifest")
print("ALL PATCHES OK")
