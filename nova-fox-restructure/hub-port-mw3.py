#!/usr/bin/env python3
# PORT MW-3 (SHIFT) onto loop base 969e9c3 in ~/nf-port-mw3.
# Extracts the motif section + test pins from the chat line (~/nf-mw3 @ 3024259)
# and applies ONLY the named port adaptations. Every replacement asserts
# exactly one hit; any miss aborts before writing.
import pathlib, sys

WT = pathlib.Path.home() / "nf-port-mw3" / "builds" / "demo73"
CHAT = pathlib.Path.home() / "nf-mw3" / "builds" / "demo73"

def rep(text, old, new, label):
    n = text.count(old)
    if n != 1:
        print(f"ABORT: {label}: expected 1 hit, got {n}")
        sys.exit(1)
    return text.replace(old, new)

# ---------- motif section from chat game3.js ----------
chat_game = (CHAT / "game3.js").read_text()
s0 = chat_game.index("// ================= MUSIC SHIFT (MW-3")
s1 = chat_game.index("const narration = {")
motif_section = chat_game[s0:s1].rstrip() + "\n"
# Adaptation 4: suppression reads the loop's curState, not resolveState().
motif_section = rep(motif_section,
    'return this.transitHold || music.resolveState() !== "BASE";',
    'return this.transitHold || music.curState !== "BASE";',
    "motif suppressed()")
motif_section = rep(motif_section,
    "// (music.resolveState()) on the motif tick, plus the game's",
    "// (music.curState, the loop engine's applied state) on the\n// motif tick, plus the game's",
    "motif header comment")
motif_section = motif_section.replace(
    "// ================= MUSIC SHIFT (MW-3, EE 1327) =================",
    "// ================= MUSIC SHIFT (MW-3, EE 1327; ported onto the\n"
    "// loop's canonical 969e9c3 engine, EE 1329+) =================", 1)

# ---------- loop game3.js edits ----------
g = (WT / "game3.js").read_text()

# MUSIC-CORE: pure bar-phase math (chat barPhase, as a core helper).
g = rep(g,
    'function musicDbToGain(db) { return Math.pow(10, db / 20); }',
    'function musicDbToGain(db) { return Math.pow(10, db / 20); }\n'
    '// MW-3 port addition: bar math for music.barGrid() — bars are 4\n'
    '// beats at the playing track\'s tempo (track 11: 2.61 s at 92 BPM).\n'
    'function musicBarPhase(tempoBpm, elapsedS) {\n'
    '  const barS = (4 * 60) / tempoBpm;\n'
    '  const idx = Math.floor(elapsedS / barS);\n'
    '  const phaseS = elapsedS - idx * barS;\n'
    '  return { barSeconds: barS, barIndex: idx, phaseS, nextBarInS: barS - phaseS };\n'
    '}',
    "core musicBarPhase")

# music fields: motif storage + BASE voice start/tempo record.
g = rep(g,
    "  basePending: null, transitFromRealm: null, duckDb: 0, preloaded: false,",
    "  basePending: null, transitFromRealm: null, duckDb: 0, preloaded: false,\n"
    "  motifInfo: null, motifGain: null, baseStartedAt: null, baseTempoBpm: 0,",
    "music fields")

# ensure(): motifDest node feeding the BASE slot gain (adaptation 2).
g = rep(g,
    """      this.slots[s] = { gain: g, voices: [], file: null };
    }
    return true;""",
    """      this.slots[s] = { gain: g, voices: [], file: null };
    }
    // MW-3 port addition: the motif layer's destination — a gain
    // node feeding the BASE slot's gain (the loop's equivalent of
    // the chat engine's slotGain.BASE); the motif synth connects
    // into it via motifDest().
    this.motifGain = ctx.createGain(); this.motifGain.gain.value = 1;
    this.motifGain.connect(this.slots.BASE.gain);
    return true;""",
    "ensure motifGain")

# crossfade(): record BASE voice start time + tempo (adaptation 1).
g = rep(g,
    """      src.start(t);
      slot.voices.push({ src, g });
    }
  },""",
    """      src.start(t);
      slot.voices.push({ src, g });
    }
    // MW-3 port addition: barGrid() needs the BASE voice's start
    // time and tempo; the loop engine recorded neither before.
    if (slot === this.slots.BASE) {
      if (buf) {
        this.baseStartedAt = t;
        this.baseTempoBpm = this.tempoForFile(file);
      } else { this.baseStartedAt = null; this.baseTempoBpm = 0; }
    }
  },""",
    "crossfade start record")

# New music methods before state(): tempoForFile, barGrid, motifDest, setMotif.
g = rep(g,
    """  // The probe surface (§1.1): every music claim a fixture may make
  // must be statable here. motif stays null until MW-3 lands.
  state() {""",
    """  // MW-3 port additions (named in the port MR entry): the tempo
  // lookup over MUSIC_MANIFEST, the BASE bar grid, the motif
  // destination node, and motif info storage.
  tempoForFile(file) {
    const man = this.manifest();
    if (!man || !man.tracks) return 0;
    const e = man.tracks.find((x) => x.file === file);
    return e ? (e.tempoBpm || 0) : 0;
  },
  barGrid() {
    if (this.curState !== "BASE" || this.baseStartedAt === null ||
        !this.baseTempoBpm || !sfx.ctx) return null;
    const now = sfx.ctx.currentTime;
    const b = musicBarPhase(this.baseTempoBpm, now - this.baseStartedAt);
    return {
      state: "BASE", trackId: this.curTrackId, tempoBpm: this.baseTempoBpm,
      barSeconds: b.barSeconds, barIndex: b.barIndex, phaseS: b.phaseS,
      nextBarInS: b.nextBarInS, nextBarAt: now + b.nextBarInS,
      startedAt: this.baseStartedAt,
    };
  },
  motifDest() {
    if (!this.motifGain) this.ensure();
    return this.motifGain;
  },
  setMotif(info) {
    this.motifInfo = info || null;
  },
  // The probe surface (§1.1): every music claim a fixture may make
  // must be statable here. motif reports setMotif's info (MW-3).
  state() {""",
    "barGrid/motifDest/setMotif methods")

# state(): wire motif through, other fields untouched (adaptation 3).
g = rep(g,
    "      duckDb: this.duckDb, motif: null,",
    "      duckDb: this.duckDb, motif: this.motifInfo,",
    "state motif wiring")

# Motif section itself, right after musicState().
g = rep(g,
    "function musicState() { return music.state(); }",
    "function musicState() { return music.state(); }\n\n" + motif_section.rstrip(),
    "motif section insert")

# Lifecycle hooks (adaptation 6: loop's equivalent points, same sites as chat).
g = rep(g,
    """  if (state.riftLink) sub.clearRiftLink(state.riftLink.id); // EE 1023: the stitch ends with the door
  state.riftLink = null;
  disposePortalView();
}""",
    """  if (state.riftLink) sub.clearRiftLink(state.riftLink.id); // EE 1023: the stitch ends with the door
  state.riftLink = null;
  disposePortalView();
  motif.onLinkCleared(); // MW-3: the shift folds with the link, any cause
}""",
    "closeRift hook")
g = rep(g,
    """function openRift(target) {
  closeRift();""",
    """function openRift(target) {
  motif.noteRetarget(); // MW-3: openRift folds the old link first — the retarget ramp pair
  closeRift();""",
    "openRift noteRetarget")
g = rep(g,
    "  ensureTunnelsForLink(state.riftLink); // EE 1034 (item 1): a standing wormhole serves this link, or this fox crafts one — permanently, and shared\n  showRiftEnd(\"a\");",
    "  ensureTunnelsForLink(state.riftLink); // EE 1034 (item 1): a standing wormhole serves this link, or this fox crafts one — permanently, and shared\n  motif.onLinkEstablished(b.realmId, state.riftLink.id); // MW-3: the shift's onset binds to establishment, not the dial gesture\n  showRiftEnd(\"a\");",
    "openRift establishment hook")
g = rep(g,
    """  for (const c of carried) carryMonsterThrough(c.m, fromEnd, c.mdx, c.mdz, 2.4);
  showRiftEnd(fromEnd === "a" ? "b" : "a");
}""",
    """  for (const c of carried) carryMonsterThrough(c.m, fromEnd, c.mdx, c.mdz, 2.4);
  showRiftEnd(fromEnd === "a" ? "b" : "a");
  motif.onArrival(); // MW-3: on arrival the destination's loop is the base — the guest motif does not resume for this link
}""",
    "crossThroughRift hook")
g = rep(g,
    "  state.transit = { link, fromEnd, other, carried, tunnel, t0: performance.now(), crossed: false };",
    "  state.transit = { link, fromEnd, other, carried, tunnel, t0: performance.now(), crossed: false };\n  motif.onTransitBegin(); // MW-3: the shift folds at transit entry — it never rides the traversal track",
    "beginTransit hook")
g = rep(g,
    """function endTransit() {
  disposeTransitMeshes();""",
    """function endTransit() {
  motif.onTransitEnd(!!(state.transit && state.transit.crossed)); // MW-3: arrival holds the fold; an abort lets the standing link's motif return fresh
  disposeTransitMeshes();""",
    "endTransit hook")

# Test hook (adaptation 5).
g = rep(g,
    "  musicState: () => musicState(),",
    "  musicState: () => musicState(),\n  musicBar: () => music.barGrid(),",
    "musicBar test hook")

(WT / "game3.js").write_text(g)

# ---------- build3.py: bake tempoBpm/loopSeconds into MUSIC_MANIFEST ----------
b = (WT / "build3.py").read_text()
TEMPOS = {
    "01-nova-prime.ogg": (79, 48.6), "02-ashfall-haven.ogg": (97, 49.5),
    "03-ni-knight.ogg": (85, 45.2), "04-logos-prime.ogg": (82, 46.8),
    "05-elven-path.ogg": (76, 50.5), "06-orchid-flow.ogg": (67, 43.0),
    "07-halycon-vector.ogg": (64, 60.0), "08-delta-wood.ogg": (76, 63.2),
    "09-best-willow.ogg": (82, 58.5), "10-plain-view.ogg": (62, 46.5),
    "11-monster-fight.ogg": (92, 52.2), "12-rift-traversal.ogg": (60, 32.0),
}
for fname, (tempo, loop) in TEMPOS.items():
    import re
    pat = re.compile(r'\("' + re.escape(fname) + r'", "([^"]+)", "([^"]+)"\)')
    m = pat.search(b)
    if not m:
        print(f"ABORT: build3 MUSIC_TRACKS row not found for {fname}"); sys.exit(1)
    b = pat.sub(f'("{fname}", "{m.group(1)}", "{m.group(2)}", {tempo}, {loop})', b, count=1)
b = rep(b, "    for _fname, _tid, _scope in MUSIC_TRACKS:",
           "    for _fname, _tid, _scope, _tempo, _loop in MUSIC_TRACKS:",
           "build3 loop vars")
b = rep(b,
    """        _entries.append({"file": _fname, "id": _tid, "scope": _scope,
                         "bytes": len(_data), "sha256": _sha})""",
    """        _entries.append({"file": _fname, "id": _tid, "scope": _scope,
                         "tempoBpm": _tempo, "loopSeconds": _loop,
                         "bytes": len(_data), "sha256": _sha})""",
    "build3 entry tempo")
b = rep(b,
    "# MUSIC_MANIFEST const is the game's asset surface: base path, and",
    "# MW-3 port addition: each entry also carries tempoBpm/loopSeconds\n"
    "# (from the set's MANIFEST.md of record, ~/nova-fox-music) so\n"
    "# music.barGrid() can read the playing track's grid from\n"
    "# MUSIC_MANIFEST track data.\n"
    "# MUSIC_MANIFEST const is the game's asset surface: base path, and",
    "build3 comment")
(WT / "build3.py").write_text(b)

# ---------- test3.mjs: MW-2 pin reword + MW-3 pins ----------
t = (WT / "test3.mjs").read_text()
t = rep(t,
    'check("MW-2: musicState() is the probe surface, exposed on NOVA_FOX3, motif null until MW-3",',
    'check("MW-2: musicState() is the probe surface, exposed on NOVA_FOX3, motif via motifInfo (MW-3 port)",',
    "MW-2 pin label")
t = rep(t,
    'mwGame.includes("duckDb: this.duckDb, motif: null,"));',
    'mwGame.includes("duckDb: this.duckDb, motif: this.motifInfo,"));',
    "MW-2 pin motif string")

chat_test = (CHAT / "test3.mjs").read_text()
t0 = chat_test.index("// === MW-3 SHIFT pins (demo73)")
t1 = chat_test.index("\nconsole.log(`\n${pass} passed")
block = chat_test[t0:t1].rstrip() + "\n"
# Adaptation: the loop's narration section marker differs from chat's.
block = rep(block,
    'game.indexOf("const narration = {")',
    'game.indexOf("// ---------- narration audio")',
    "pin section slice marker")
# Adaptation: the mock engine drives the loop's curState (via a getter
# over the same env.engine the chat pins set), not resolveState().
block = rep(block,
    """    env.music = {
      resolveState: () => env.engine,
      setMotif: (i) => { env.probe = i; },""",
    """    env.music = {
      setMotif: (i) => { env.probe = i; },""",
    "pin mock music")
block = rep(block,
    "    env.paletteFor = paletteFor;",
    '    Object.defineProperty(env.music, "curState", { get: () => env.engine });\n'
    "    env.paletteFor = paletteFor;",
    "pin mock curState getter")

extra = """
// === MW-3 PORT additions (loop adaptations, EE 1329+) ===
{
  console.log("\\n== MW-3 port: loop-engine adaptations ==");
  const game = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  const build = readFileSync(new URL("./build3.py", import.meta.url), "utf8");
  check("MW-3 port: barGrid reads the BASE voice's recorded start + manifest tempo, null when nothing plays",
    game.includes("this.baseStartedAt = t;") &&
    game.includes("this.baseTempoBpm = this.tempoForFile(file);") &&
    game.includes('if (this.curState !== "BASE" || this.baseStartedAt === null') &&
    game.includes("return e ? (e.tempoBpm || 0) : 0;"));
  check("MW-3 port: motifDest is a gain node created in ensure(), connected to the BASE slot gain, gain 1",
    game.includes("this.motifGain = ctx.createGain(); this.motifGain.gain.value = 1;") &&
    game.includes("this.motifGain.connect(this.slots.BASE.gain);") &&
    game.includes("motifDest() {"));
  check("MW-3 port: musicBar test hook stands beside musicState, and state() reports motifInfo",
    game.includes("musicBar: () => music.barGrid(),") &&
    game.includes("musicState: () => musicState(),") &&
    game.includes("duckDb: this.duckDb, motif: this.motifInfo,"));
  const coreAt = game.indexOf("// MUSIC-CORE-BEGIN");
  const coreEnd = game.indexOf("// MUSIC-CORE-END");
  const coreSrc = (coreAt >= 0 && coreEnd > coreAt) ? game.slice(coreAt, coreEnd) : "";
  const ph = coreSrc ? new Function(coreSrc +
    "\\nreturn { musicBarPhase };")().musicBarPhase : null;
  check("MW-3 port: bar phase math — 4 beats at 92 BPM is one 2.61 s fight bar; at 60 BPM a 4.0 s bar",
    !!ph && Math.abs(ph(92, 0).barSeconds - 240 / 92) < 1e-9 &&
    ph(92, 240 / 92).barIndex === 1 && Math.abs(ph(92, 240 / 92).phaseS) < 1e-9 &&
    ph(60, 5).barSeconds === 4 && ph(60, 5).barIndex === 1 && ph(60, 5).phaseS === 1);
  const eeM = game.match(/NF_SHIP_EE:(\\d+)/);
  let man = null;
  try {
    man = JSON.parse(readFileSync(new URL(`./assets/${eeM[1]}/music/manifest.json`, import.meta.url), "utf8"));
  } catch (e) { /* named by the check */ }
  const novaE = man && man.tracks ? man.tracks.find((x) => x.file === "01-nova-prime.ogg") : null;
  const fightE = man && man.tracks ? man.tracks.find((x) => x.file === "11-monster-fight.ogg") : null;
  check("MW-3 port: MUSIC_MANIFEST track data carries tempoBpm/loopSeconds from the set of record (Nova 79 BPM, fight 92 BPM)",
    build.includes('"tempoBpm": _tempo, "loopSeconds": _loop,') &&
    !!novaE && novaE.tempoBpm === 79 && novaE.loopSeconds === 48.6 &&
    !!fightE && fightE.tempoBpm === 92);
}
"""
anchor = "\nconsole.log(`\n${pass} passed"
if t.count(anchor) != 1:
    print("ABORT: test summary anchor count", t.count(anchor)); sys.exit(1)
t = t.replace(anchor, "\n" + block + extra + anchor)
(WT / "test3.mjs").write_text(t)
print("PORT APPLIED OK")
