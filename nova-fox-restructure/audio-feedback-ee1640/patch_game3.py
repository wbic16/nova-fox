#!/usr/bin/env python3
# EE 1641 audio-feedback producer patch for game3.js (demo146).
# Every replacement is anchor-asserted; a missed anchor aborts.
import sys

p = "game3.js"
src = open(p, encoding="utf-8").read()

def rep(old, new, count=1, label=""):
    global src
    n = src.count(old)
    assert n == count, f"{label}: anchor found {n}x, expected {count}: {old[:80]!r}"
    src = src.replace(old, new)

# --- 1. sfx voices become profiled -------------------------------------------
rep("""  step() {
    this.stepAlt = !this.stepAlt;
    this.noise({ peak: 0.10, decay: 0.07, freq: this.stepAlt ? 500 : 380 });
  },
  jump() { this.tone(300, { type: "sine", peak: 0.15, decay: 0.18, slide: 160 }); },
  land() { this.noise({ peak: 0.16, decay: 0.1, freq: 220, type: "lowpass" }); },""",
"""  step(p) {
    this.stepAlt = !this.stepAlt;
    const pr = p || { freq: this.stepAlt ? 500 : 380, peak: 0.10 };
    this.noise({ peak: pr.peak, decay: 0.07, freq: pr.freq });
  },
  jump(p) {
    const pr = p || { hz: 300, peak: 0.15, slide: 160 };
    this.tone(pr.hz, { type: "sine", peak: pr.peak, decay: 0.18, slide: pr.slide });
  },
  land(p) {
    const pr = p || { thumpHz: 148, noiseHz: 220, peak: 0.16, decay: 0.1 };
    this.noise({ peak: pr.peak, decay: pr.decay, freq: pr.noiseHz, type: "lowpass" });
    this.tone(pr.thumpHz, { type: "sine", peak: pr.peak * 0.7, decay: pr.decay, slide: -30 });
  },""", label="sfx step/jump/land")

rep("""  strikeHit() { this.noise({ peak: 0.3, decay: 0.12, freq: 1400 }); },""",
"""  strikeHit(p) {
    const pr = p || { freq: 1400, peak: 0.3 };
    this.noise({ peak: pr.peak, decay: 0.12, freq: pr.freq });
  },
  pulse() {
    // F-GAME-107 (EE 1641): the greeter's pulse, heard by the fox
    // who sends it — a soft echolocation beat at fox register.
    // The heal chime stays the receiver's alone (mpOnPulse).
    if (!this.ctx || this.muted) return;
    this.stats.pulseBeats = (this.stats.pulseBeats || 0) + 1;
    this.tone(494, { type: "sine", peak: 0.07, decay: 0.4, slide: -140 });
    this.tone(988, { type: "sine", peak: 0.03, decay: 0.3, delay: 0.05 });
  },
  meet(semiA, semiB, first) {
    // F-GAME-109 (EE 1641): a Homecoming meeting sounds — two
    // pentatonic notes pitched from the met character's own id
    // (audiofx.js meetProfile), fuller on a first meeting.
    [semiA, semiB].forEach((st, i) =>
      this.tone(392 * Math.pow(2, st / 12), { type: "sine", peak: first ? 0.16 : 0.11, decay: 0.7, delay: i * 0.11 }));
  },
  panel(open) {
    // F-GAME-108 (EE 1641): a panel answers the hand — a soft
    // paper tick, open a step above close.
    this.tone(open ? 660 : 520, { type: "triangle", peak: 0.06, decay: 0.09 });
    this.noise({ peak: 0.03, decay: 0.05, freq: open ? 1800 : 1400, type: "highpass" });
  },
  refuse() {
    // F-GAME-108: the sign-in card's refusal, in the card.
    this.tone(160, { type: "square", peak: 0.07, decay: 0.22, slide: -40 });
  },""", label="sfx strikeHit + new voices")

# --- 2. afx glue state (before doJump) ---------------------------------------
rep("""// The jump, one verb for every input path (Space, the touch""",
"""// ---------- audio feedback profiles in play (EE 1641) ----------------------
// audiofx.js profiles, sequenced per verb. afxState is the probe's
// read of what actually sounded (NOVA_FOX3.audioFxState) — the
// played verification reads its evidence here, not from intent.
let afxHopSeq = 0, afxStepSeq = 0, afxSwingSeq = 0, afxHitSeq = 0;
let afxDanceUntil = 0, afxDanceBeats = 0;
const afxState = { lifts: 0, lands: 0, steps: 0, lastLiftHz: 0, lastLandHz: 0, lastLandSurface: "", landHzLog: [] };
function afxSurfaceHere() {
  const b = baseBlockAt(sub, state.realm, Math.floor(state.pos.x), Math.floor(state.pos.y) - 1, Math.floor(state.pos.z));
  return surfaceClassFromBlock(b, BLOCK);
}

// The jump, one verb for every input path (Space, the touch""",
    label="afx glue")

# --- 3. doJump ----------------------------------------------------------------
rep("    sfx.jump(); humNoteFoxAction();",
"""    const lp = hopLiftProfile({ vy: 8.8, seq: ++afxHopSeq });
    afxState.lifts++; afxState.lastLiftHz = lp.hz;
    sfx.jump(lp); humNoteFoxAction();""", label="doJump")

# --- 4. landing: every landing sounds -----------------------------------------
rep("    if (!wasGround && Math.abs(prevVy) > 9) sfx.land();",
"""    if (!wasGround) {
      const surf = afxSurfaceHere();
      const pr = hopLandProfile({ impact: Math.abs(prevVy), surface: surf, dance: performance.now() < afxDanceUntil, seq: afxDanceBeats });
      afxState.lands++; afxState.lastLandHz = pr.thumpHz; afxState.lastLandSurface = surf;
      afxState.landHzLog.push(Math.round(pr.thumpHz)); if (afxState.landHzLog.length > 12) afxState.landHzLog.shift();
      sfx.land(pr);
    }""", label="landing")

# --- 5. steps ------------------------------------------------------------------
rep("    if (Math.sin(prevPhase) > 0 && Math.sin(state.bobPhase) <= 0) { sfx.step(); humNoteFoxAction(); }",
"""    if (Math.sin(prevPhase) > 0 && Math.sin(state.bobPhase) <= 0) {
      const sp = stepProfile({ surface: afxSurfaceHere(), alt: sfx.stepAlt, seq: ++afxStepSeq });
      afxState.steps++;
      if (!charPlay("fox-step", { gain: 0.5, rate: sp.rate })) sfx.step(sp);
      humNoteFoxAction();
    }""", label="step")

# --- 6. swings, function-sliced -------------------------------------------------
def slice_rep(fname, old, new, label):
    global src
    i = src.index("function " + fname)
    j = src.index("\nfunction ", i + 10)
    seg = src[i:j]
    assert seg.count(old) == 1, f"{label}: slice anchor {seg.count(old)}x in {fname}"
    src = src[:i] + seg.replace(old, new) + src[j:]

slice_rep("tryStrike", "sfx.noise({ peak: 0.08, decay: 0.08, freq: 2000 }); // the swing itself",
          "const swp = swingProfile({ charged, seq: ++afxSwingSeq }); sfx.noise({ peak: swp.peak, decay: 0.08, freq: swp.freq }); // the swing itself",
          "swing tryStrike")
slice_rep("tryShapeStrike", "sfx.noise({ peak: 0.08, decay: 0.08, freq: 2000 }); // the swing itself",
          "const swp = swingProfile({ charged: false, seq: ++afxSwingSeq }); sfx.noise({ peak: swp.peak, decay: 0.08, freq: swp.freq }); // the swing itself",
          "swing tryShapeStrike")

# --- 7. strike hit + hurt assets -------------------------------------------------
rep("sfx.strikeHit();", "sfx.strikeHit(hitProfile({ landed, seq: ++afxHitSeq }));", count=2, label="strikeHit sites")
rep("sfx.monsterHurt(m.kind);", "sfx.monsterHurt(m.kind); charHurt(m.kind);", label="monsterHurt m")
rep("sfx.monsterHurt(best.kind);", "sfx.monsterHurt(best.kind); charHurt(best.kind);", label="monsterHurt best")
rep("sfx.hurt();", 'sfx.hurt(); charPlay("fox-hurt", { gain: 0.8 });', label="fox hurt")

# --- 8. pulse send ----------------------------------------------------------------
rep("  mp.pulsesSent++;", "  mp.pulsesSent++;\n  sfx.pulse(); // F-GAME-107: the send sounds, inside the same cooldown gate", label="pulse")

# --- 9. meeting ---------------------------------------------------------------------
rep("""  const rec = collectRecords.get(entry.id);
  if (rec) toast(collectBeatText(rec, variant, collectState.grants[entry.id]), 9000);""",
"""  const mprof = meetProfile(entry.id, variant);
  sfx.meet(mprof.semiA, mprof.semiB, mprof.first); // F-GAME-109: the meeting sounds
  const rec = collectRecords.get(entry.id);
  if (rec) toast(collectBeatText(rec, variant, collectState.grants[entry.id]), 9000);""",
    label="collectMeet")

# --- 10. panels ----------------------------------------------------------------------
rep("""function toggleBoard(force) {
  const el = $("board");
  const show = force !== undefined ? force : el.style.display !== "block";
  el.style.display = show ? "block" : "none";
  if (show) renderBoard();
}""",
"""function toggleBoard(force) {
  const el = $("board");
  const show = force !== undefined ? force : el.style.display !== "block";
  el.style.display = show ? "block" : "none";
  sfx.panel(show); // F-GAME-108
  if (show) renderBoard();
}""", label="toggleBoard")

rep("""  el.style.display = show ? "block" : "none";
  if (show) {
    renderIdeas();
    if (document.exitPointerLock) document.exitPointerLock();
  }""",
"""  el.style.display = show ? "block" : "none";
  sfx.panel(show); // F-GAME-108: the telling door's panel answers too
  if (show) {
    renderIdeas();
    if (document.exitPointerLock) document.exitPointerLock();
  }""", label="toggleIdeas")

rep("""function toggleRealms(force) {
  const el = $("realms");
  const show = force !== undefined ? force : el.style.display !== "block";
  el.style.display = show ? "block" : "none";
  if (show) renderRealms();
}""",
"""function toggleRealms(force) {
  const el = $("realms");
  const show = force !== undefined ? force : el.style.display !== "block";
  el.style.display = show ? "block" : "none";
  sfx.panel(show); // F-GAME-108
  if (show) renderRealms();
}""", label="toggleRealms")

# --- 11. sign-in card ------------------------------------------------------------------
rep("""  if (ans && ans.paid) {
    if (note) note.textContent = "the gateway confirms your code — this session is paid. Welcome back.";""",
"""  if (ans && ans.paid) {
    sfx.chime(); // F-GAME-108: the confirmation answers in the card
    if (note) note.textContent = "the gateway confirms your code — this session is paid. Welcome back.";""",
    label="auth confirm")
rep("""  } else if (ans) {
    if (note) note.textContent = "the gateway did not confirm that code""",
"""  } else if (ans) {
    sfx.refuse(); // F-GAME-108: the refusal answers in the card
    if (note) note.textContent = "the gateway did not confirm that code""",
    label="auth refuse")
rep("""$("btn-auth-dismiss").addEventListener("click", () => dismissAuthPrompt());""",
"""$("btn-auth-dismiss").addEventListener("click", () => { sfx.panel(false); dismissAuthPrompt(); });""",
    label="auth dismiss")

# --- 12. hum dance window ------------------------------------------------------------------
rep("    humDanceFiredEpisode = true; danceCuesShown++;",
"""    humDanceFiredEpisode = true; danceCuesShown++;
    afxDanceUntil = now + 3000; afxDanceBeats = danceCuesShown; // F-GAME-106: hops in the dance's wake land as dance""",
    label="hum dance window")

# --- 13. fight events: keeper-call / glimmer-call ----------------------------------------------
rep("""    if (ev.action === "morph") {
      sfx.monsterMorph(ev.kind);""",
"""    if (ev.action === "morph") {
      sfx.monsterMorph(ev.kind);
      if (ev.kind === "guardian") charPlay("keeper-call", { gain: 0.9 }); // F-GAME-37: the stage strain is the Keeper's call (Heart-Bared rides this seam)
      else if (ev.kind === "surface") charPlay("glimmer-call", { gain: 0.8 }); // the Glimmer's call is its morph strain, as designed""",
    label="morph calls")
rep("""    if (ev.action === "roar") { sfx.monsterMorph(ev.kind);""",
"""    if (ev.action === "roar") { sfx.monsterMorph(ev.kind); charPlay("keeper-call", { gain: 0.9 }); /* F-GAME-37 */""",
    label="roar call")

# --- 14. intro motifs ------------------------------------------------------------------------------
slice_rep("startIntro", "  state.introUntil = performance.now() + 2100;",
"""  state.introUntil = performance.now() + 2100;
  const motifName = CHAR_KIND_MOTIF[kind];
  if (motifName) { if (charIntroMotif && charIntroMotif !== motifName) charStop(charIntroMotif); charIntroMotif = motifName; charPlayLoop(motifName, { gain: 0.5 }); } // F-GAME-34: the kind's motif under its card""",
          "startIntro motif")

# --- 15. splash: fox-motif ends with the splash ---------------------------------------------------------
rep("""function dismissSplash() {
  if (!state.splash) return;
  state.splash = false;""",
"""function dismissSplash() {
  if (!state.splash) return;
  state.splash = false;
  charStop("fox-motif"); // F-GAME-34: the motif's surface is the splash""",
    label="dismissSplash")

# --- 16. charTick rides stepJoy ----------------------------------------------------------------------------
n = src.count("  refreshJoyPortraits(false);\n}")
assert n >= 1, "stepJoy tail anchor missing"
src = src.replace("  refreshJoyPortraits(false);\n}", "  refreshJoyPortraits(false);\n  charTick(now);\n}", 1)

# --- 17. the character-audio block, before the go banner ------------------------------------------------------
CHAR_BLOCK = r"""
// ---------- character audio: the 18-sound set, wired (EE 1641) -------------
// CHARACTER-AUDIO-DESIGN §4's trigger map; fixtures F-GAME-34..39.
// The set ships as files under assets/<EE>/character/ with
// CHAR_AUDIO_MANIFEST baked by build3.py (sha256-verified against
// the set's MANIFEST.md at build time — a mismatch fails the
// build). Here: fetch + decode once the sfx context stands. A
// file that fails to load leaves that character on its synth
// voice alone, logged once — never a substitute asset presented
// as the set. Playback rides the sfx bus (sfx.master): the one
// mute rules it, the tab hold suspends it, motifs and idles duck
// under narration. No character sound fires from a menu surface
// (F-GAME-39): the splash's fox-motif is its designed surface
// (the portrait's first draw), and every other leg waits for
// the splash to step aside.
const CHAR_KIND_HURT = { wisp: "wisp-hurt", surface: "glimmer-hurt", guardian: "keeper-hurt", husk: "husk-hurt" };
const CHAR_KIND_MOTIF = { wisp: "wisp-motif", surface: "glimmer-motif", guardian: "keeper-motif", husk: "husk-motif" };
const charBuffers = new Map();
const charCounts = {};
const charLoops = new Map(); // name -> { src, gainNode, base }
let charInitDone = false, charInitLogged = false;
let charIntroMotif = null;
let charPrevSpeaking = null;
let charIdleAt = 0;
function charStartInit() {
  if (charInitDone) return;
  if (typeof CHAR_AUDIO_MANIFEST === "undefined" || !CHAR_AUDIO_MANIFEST) {
    if (!charInitLogged) { charInitLogged = true; console.log("[char-audio] no manifest baked; characters keep their synth voices"); }
    return;
  }
  if (!sfx.ctx) return;
  charInitDone = true;
  const base = CHAR_AUDIO_MANIFEST.base;
  for (const name of Object.keys(CHAR_AUDIO_MANIFEST.files)) {
    fetch(base + name + ".ogg")
      .then((r) => { if (!r.ok) throw new Error("http " + r.status); return r.arrayBuffer(); })
      .then((ab) => sfx.ctx.decodeAudioData(ab))
      .then((buf) => { charBuffers.set(name, buf); if (name === "fox-motif" && state.splash) charPlayLoop("fox-motif", { gain: 0.4 }); })
      .catch(() => { if (!charInitLogged) { charInitLogged = true; console.log("[char-audio] a character file failed to load; that character keeps its synth voice"); } });
  }
}
function charPlay(name, { gain = 0.7, rate = 1 } = {}) {
  if (!sfx.ctx || sfx.muted || sfx.ctx.state !== "running") return false;
  const buf = charBuffers.get(name);
  if (!buf) return false;
  try {
    const src = sfx.ctx.createBufferSource(); src.buffer = buf; src.playbackRate.value = rate;
    const g = sfx.ctx.createGain(); g.gain.value = gain;
    src.connect(g).connect(sfx.master); src.start();
    charCounts[name] = (charCounts[name] || 0) + 1;
    return true;
  } catch (e) { return false; }
}
function charPlayLoop(name, { gain = 0.4 } = {}) {
  if (charLoops.has(name)) return true;
  if (!sfx.ctx || sfx.muted || sfx.ctx.state !== "running") return false;
  const buf = charBuffers.get(name);
  if (!buf) return false;
  try {
    const src = sfx.ctx.createBufferSource(); src.buffer = buf; src.loop = true;
    const g = sfx.ctx.createGain(); g.gain.value = gain;
    src.connect(g).connect(sfx.master); src.start();
    charLoops.set(name, { src, gainNode: g, base: gain });
    charCounts[name] = (charCounts[name] || 0) + 1;
    return true;
  } catch (e) { return false; }
}
function charStop(name) {
  const l = charLoops.get(name);
  if (!l) return;
  charLoops.delete(name);
  try { l.gainNode.gain.linearRampToValueAtTime(0, sfx.ctx.currentTime + 0.2); l.src.stop(sfx.ctx.currentTime + 0.25); } catch (e) { /* already silent */ }
}
function charHurt(kind) {
  const n = CHAR_KIND_HURT[kind];
  if (n) charPlay(n, { gain: 0.85 });
}
// The per-frame character-audio seam, ridden from stepJoy: the
// guide motif while the guide panel stands, Joy's call at her
// speaking edge and her idle while she is present and quiet —
// never a Joy sound over her spoken narration (F-GAME-36) — the
// intro motif ending with its card, narration ducking for the
// loops, and the near idles of the wisp and the husk.
function charTick(now) {
  charStartInit();
  const speaking = (typeof narration !== "undefined" && narration && narration.speakingId) ? narration.speakingId : null;
  if (speaking && !charPrevSpeaking) charPlay("joy-call", { gain: 0.6 });
  charPrevSpeaking = speaking;
  const live = !state.splash && !state.dead;
  const guideEl = $("guide");
  if (live && guideEl && guideEl.style.display !== "none" && !state.guideDone) charPlayLoop("joy-motif", { gain: 0.35 }); else charStop("joy-motif");
  if (live && joyMesh && !speaking) charPlayLoop("joy-idle", { gain: 0.22 }); else charStop("joy-idle");
  if (charIntroMotif && now > state.introUntil) { charStop(charIntroMotif); charIntroMotif = null; }
  for (const [name, l] of charLoops) {
    const duck = (name.endsWith("motif") || name.endsWith("idle")) && speaking ? 0.4 : 1;
    try { l.gainNode.gain.value = l.base * duck; } catch (e) { /* node gone */ }
  }
  if (live && now - charIdleAt > 4000) {
    charIdleAt = now;
    for (const m of sub.monsters) {
      if (!m.alive || m.realmId !== state.realm || (m.fightTicks || 0) > 0) continue;
      const p = monsterWorldPos(m);
      const d2 = (p.x - state.pos.x) * (p.x - state.pos.x) + (p.z - state.pos.z) * (p.z - state.pos.z);
      if (d2 > 100) continue;
      if (m.kind === "wisp") charPlay("wisp-idle", { gain: 0.3 });
      else if (m.kind === "husk") charPlay("husk-idle", { gain: 0.3 });
    }
  }
}

"""
i = src.index("// ---------- go ")
src = src[:i] + CHAR_BLOCK.lstrip("\n") + src[i:]

# --- 18. probes ----------------------------------------------------------------------------------------------
rep("  sfxStats: () => ({ ...sfx.stats }),",
"""  sfxStats: () => ({ ...sfx.stats }),
  audioFxState: () => ({ ...afxState, landHzLog: [...afxState.landHzLog] }),
  charAudioState: () => ({ loaded: charBuffers.size, counts: { ...charCounts }, loops: [...charLoops.keys()] }),""",
    label="probes")

open(p, "w", encoding="utf-8").write(src)
print("game3.js patched OK")
