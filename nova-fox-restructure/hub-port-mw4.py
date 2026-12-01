#!/usr/bin/env python3
"""MW-4 port: game3.js edits on the loop engine (nf-port-mw4)."""
import pathlib, sys
p = pathlib.Path.home() / "nf-port-mw4/builds/demo73/game3.js"
s = p.read_text()

def rep(old, new, label):
    global s
    n = s.count(old)
    if n != 1:
        print(f"FAIL {label}: count={n}"); sys.exit(1)
    s = s.replace(old, new)
    print(f"ok {label}")

# 1. fields
rep(
"  motifInfo: null, motifGain: null, baseStartedAt: null, baseTempoBpm: 0,\n",
"  motifInfo: null, motifGain: null, baseStartedAt: null, baseTempoBpm: 0,\n"
"  // MW-4 port: per-slot voice start records (the MW-3 barGrid\n"
"  // machinery, extended from BASE to TRANSIT/FIGHT so their bar\n"
"  // grids exist too) + the pending whole-bar swap.\n"
"  slotStartedAt: { BASE: null, TRANSIT: null, FIGHT: null },\n"
"  slotTempoBpm: { BASE: 0, TRANSIT: 0, FIGHT: 0 },\n"
"  audibleState: \"BASE\", pendingSwap: null,\n",
"fields")

# 2. crossfade per-slot recording
rep(
"""    if (slot === this.slots.BASE) {
      if (buf) {
        this.baseStartedAt = t;
        this.baseTempoBpm = this.tempoForFile(file);
      } else { this.baseStartedAt = null; this.baseTempoBpm = 0; }
    }
  },""",
"""    if (slot === this.slots.BASE) {
      if (buf) {
        this.baseStartedAt = t;
        this.baseTempoBpm = this.tempoForFile(file);
      } else { this.baseStartedAt = null; this.baseTempoBpm = 0; }
    }
    // MW-4 port: the same start-time recording for every slot, so
    // TRANSIT/FIGHT grids exist for the swap executor (gridForSlot).
    for (const nm of ["BASE", "TRANSIT", "FIGHT"]) {
      if (this.slots[nm] === slot) {
        if (buf) {
          this.slotStartedAt[nm] = t;
          this.slotTempoBpm[nm] = this.tempoForFile(file);
        } else { this.slotStartedAt[nm] = null; this.slotTempoBpm[nm] = 0; }
      }
    }
  },""",
"crossfade recording")

# 3. transition -> executor
old_transition = """  transition(want) {
    const prev = this.curState;
    this.curState = want;
    let fade = MUSIC_TRANSIT_XFADE_S;
    if (prev === "TRANSIT" && want === "BASE" &&
        this.transitFromRealm !== state.realm) {
      fade = MUSIC_XFADE_S; // §2.5: arrival exits by the realm crossfade
    }
    if (prev !== want) this.setSlotLevel(prev, 0, fade);
    if (want === "BASE") this.playBase(state.realm, fade);
    else if (want === "TRANSIT") {
      this.transitFromRealm = state.realm;
      this.playSlot("TRANSIT", MUSIC_TRANSIT_FILE, fade);
    } else if (want === "FIGHT") {
      // Skeleton only: MW-4 replaces this plain crossfade with
      // track 11's whole-bar swap executor (§3 contract).
      this.playSlot("FIGHT", MUSIC_FIGHT_FILE, fade);
    }
  },"""
new_transition = """  // MW-4 port (§3): the whole-bar swap executor, inside the loop's
  // poll-driven transition(). curState is the resolved state (set
  // at once — the probe and motif suppression read it); audibleState
  // is what is actually sounding. A transition involving FIGHT in
  // either direction defers to the outgoing (audible) state's next
  // bar line: the incoming track enters on its bar 1 and the
  // crossfade lasts one fight bar (4 beats at 92 BPM = 2.61 s). At
  // the bar line _executeSwap recomputes the wanted state from the
  // live battleOn / state.transit, so a FIGHT exit lands on TRANSIT
  // or BASE as matters then stand, never on a remembered target.
  // Non-FIGHT transitions keep the loop's plain fades (1.2 s
  // transit entry/abort, 2.5 s arrival-to-new-realm, in
  // transition() below). _cancelSwap is the executor's internal /
  // test surface: a swap reversed before its bar line is
  // cancelled, never executed.
  fightBarSeconds() {
    const bpm = this.tempoForFile(MUSIC_FIGHT_FILE) || 92;
    return (4 * 60) / bpm;
  },
  gridForSlot(name) {
    const started = this.slotStartedAt[name];
    const tempo = this.slotTempoBpm[name];
    if (started === null || started === undefined || !tempo || !sfx.ctx) return null;
    const now = sfx.ctx.currentTime;
    const b = musicBarPhase(tempo, now - started);
    return {
      state: name, trackId: this.slots[name] ? musicStem(this.slots[name].file) : null,
      tempoBpm: tempo, barSeconds: b.barSeconds, barIndex: b.barIndex,
      phaseS: b.phaseS, nextBarInS: b.nextBarInS, nextBarAt: now + b.nextBarInS,
      startedAt: started,
    };
  },
  planBarSwap(grid, fadeS, nowS) {
    if (!grid) return { executeAt: nowS, delayS: 0, fadeS };
    return { executeAt: grid.nextBarAt, delayS: Math.max(0, grid.nextBarAt - nowS), fadeS };
  },
  _cancelSwap() {
    this.pendingSwap = null;
  },
  _executeSwap() {
    const pend = this.pendingSwap;
    if (!pend) return;
    this.pendingSwap = null;
    const want = musicResolveState(battleOn, !!state.transit);
    this.curState = want;
    if (want === this.audibleState) return;
    this._doAudible(want, pend.fadeS);
  },
  _doAudible(want, fade) {
    const prev = this.audibleState;
    this.audibleState = want;
    if (prev !== want) this.setSlotLevel(prev, 0, fade);
    if (want === "BASE") this.playBase(state.realm, fade);
    else if (want === "TRANSIT") {
      this.transitFromRealm = state.realm;
      this.playSlot("TRANSIT", MUSIC_TRANSIT_FILE, fade);
    } else if (want === "FIGHT") {
      this.playSlot("FIGHT", MUSIC_FIGHT_FILE, fade);
    }
  },
  transition(want) {
    const prev = this.curState;
    this.curState = want;
    if (this.pendingSwap) {
      if (want === this.pendingSwap.toState) return;
      this._cancelSwap();
      if (want === this.audibleState) return;
    }
    if (want === this.audibleState) return;
    let fade = MUSIC_TRANSIT_XFADE_S;
    if (prev === "TRANSIT" && want === "BASE" &&
        this.transitFromRealm !== state.realm) {
      fade = MUSIC_XFADE_S; // §2.5: arrival exits by the realm crossfade
    }
    if (want !== "FIGHT" && this.audibleState !== "FIGHT") {
      this._doAudible(want, fade);
      return;
    }
    const grid = this.gridForSlot(this.audibleState);
    const plan = this.planBarSwap(grid, this.fightBarSeconds(),
      sfx.ctx ? sfx.ctx.currentTime : 0);
    if (plan.delayS <= 0) { this._doAudible(want, plan.fadeS); return; }
    this.pendingSwap = {
      fromState: this.audibleState, toState: want,
      executeAt: plan.executeAt, fadeS: plan.fadeS, delayS: plan.delayS,
    };
  },"""
rep(old_transition, new_transition, "transition executor")

# 4. tick: realm guard + swap execution
rep(
'      if (this.curState === "BASE") this.playBase(state.realm);',
'      if (this.curState === "BASE" && !this.pendingSwap) this.playBase(state.realm);',
"tick realm guard")
rep(
"""    const want = musicResolveState(battleOn, !!state.transit);
    if (want !== this.curState) this.transition(want);""",
"""    const want = musicResolveState(battleOn, !!state.transit);
    if (want !== this.curState) this.transition(want);
    else if (this.pendingSwap && sfx.ctx &&
        sfx.ctx.currentTime >= this.pendingSwap.executeAt) this._executeSwap();""",
"tick swap execution")

# 5. state(): pendingSwap
rep(
"      duckDb: this.duckDb, motif: this.motifInfo,\n    };",
"      duckDb: this.duckDb, motif: this.motifInfo,\n"
"      pendingSwap: this.pendingSwap ? {\n"
"        fromState: this.pendingSwap.fromState, toState: this.pendingSwap.toState,\n"
"        executeAt: this.pendingSwap.executeAt, fadeS: this.pendingSwap.fadeS,\n"
"      } : null,\n"
"    };",
"state pendingSwap")

# 6. MUSIC STATES marker section after the motif object
rep(
"function applyMusicVolume() { music.applyVolume(); }\n\n// ---------- narration audio (feedback #3) ---------------------------------",
"""function applyMusicVolume() { music.applyVolume(); }

// ================= MUSIC STATES (MW-4 port, EE 1329+) =================
// The transit/fight state executors, adapted to the loop engine
// per the EE 1328 collision resolution: there is no stateEdges
// object and no request/release edge API on this line — the loop
// is poll-driven, music.tick() derives the wanted state from
// battleOn / state.transit, music.transition() carries the
// transit fades, and its FIGHT path is the whole-bar swap
// executor (fightBarSeconds / gridForSlot / planBarSwap /
// _executeSwap, with _cancelSwap as its internal/test surface).
// While a bar swap waits, musicState().pendingSwap states it.

// ---------- narration audio (feedback #3) ---------------------------------""",
"music states section")

p.write_text(s)
print("game3.js written", len(s))
