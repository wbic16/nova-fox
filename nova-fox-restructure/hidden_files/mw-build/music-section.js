// ---------- music (MW-1/MW-2: the realm loops ride one bus) ---------------
// The wiring design of record is MUSIC-WIRING-DESIGN.md (EE 1323)
// §1-§3. MW-2 delivers the engine: the bus, the duck, the state
// machine skeleton (BASE/TRANSIT/FIGHT, priority FIGHT > TRANSIT >
// BASE), realm crossfades, and the musicState() probe surface. The
// rift-shift motif synth is MW-3; the fight/transit edge executors
// (bar-line swap, transit hooks) are MW-4 — the transitions below
// are the skeleton those executors will refine, not the contract.
// MUSIC-CORE-BEGIN — pure helpers; test3.mjs extracts this block
// verbatim and pins the values, so keep it free of DOM/Audio refs.
const MUSIC_BUS_GAIN = 0.20;       // §1.1: nominal bus, re sfx.master
const MUSIC_DUCK_DB = -9;          // §1.3: narration duck depth
const MUSIC_DUCK_ATTACK_S = 0.12;  // §1.3 duck attack
const MUSIC_DUCK_RELEASE_S = 0.7;  // §1.3 duck release
const MUSIC_XFADE_S = 2.5;         // §1.2 realm crossfade, equal-power
const MUSIC_TRANSIT_XFADE_S = 1.2; // §2.5 transit entry/abort crossfade
const MUSIC_SUSTAIN_DB = -6;       // §1.4/D-6 sustain level, unloaded realm
const MUSIC_TRACK_BY_REALM = {
  nova: "01-nova-prime.ogg", ashfall: "02-ashfall-haven.ogg",
  "ni-knight": "03-ni-knight.ogg", logos: "04-logos-prime.ogg",
  elven: "05-elven-path.ogg", orchid: "06-orchid-flow.ogg",
  halycon: "07-halycon-vector.ogg", delta: "08-delta-wood.ogg",
  willow: "09-best-willow.ogg", plain: "10-plain-view.ogg",
};
const MUSIC_FIGHT_FILE = "11-monster-fight.ogg";
const MUSIC_TRANSIT_FILE = "12-rift-traversal.ogg";
function musicTrackForRealm(realmId) {
  return Object.prototype.hasOwnProperty.call(MUSIC_TRACK_BY_REALM, realmId)
    ? MUSIC_TRACK_BY_REALM[realmId] : null; // Trust Fall: no track (D-2)
}
function musicResolveState(fight, transit) {
  if (fight) return "FIGHT";       // §3 total order: FIGHT > TRANSIT > BASE
  if (transit) return "TRANSIT";
  return "BASE";
}
function musicDuckDbFor(narrationActive) {
  return narrationActive ? MUSIC_DUCK_DB : 0;
}
function musicBusGainFor(settingsMusic) {
  const m = (typeof settingsMusic === "number" && isFinite(settingsMusic))
    ? settingsMusic : 1;
  return MUSIC_BUS_GAIN * m;       // §1.1/D-3: SETTINGS.music rides the bus
}
function musicDbToGain(db) { return Math.pow(10, db / 20); }
function musicStem(file) { return file ? file.replace(/\.ogg$/, "") : null; }
// MUSIC-CORE-END

const music = {
  bus: null, duck: null, slots: {},
  buffers: new Map(), failed: new Set(), loading: new Map(),
  curState: "BASE", curTrackId: null, curRealm: null, baseRealm: null,
  basePending: null, transitFromRealm: null, duckDb: 0, preloaded: false,
  manifest() {
    return (typeof MUSIC_MANIFEST !== "undefined") ? MUSIC_MANIFEST : null;
  },
  // The chain (§1.1): per-state gains -> musicBus -> duckGain ->
  // sfx.master. Built lazily on the first tick that finds sfx.ctx —
  // music shares sfx's context and its first-gesture unlock path and
  // never creates an AudioContext of its own.
  ensure() {
    if (this.bus) return true;
    if (!sfx.ctx || !sfx.master) return false;
    const ctx = sfx.ctx;
    this.duck = ctx.createGain(); this.duck.gain.value = 1;
    this.bus = ctx.createGain();
    this.bus.gain.value = musicBusGainFor(SETTINGS.music);
    this.bus.connect(this.duck); this.duck.connect(sfx.master);
    for (const s of ["BASE", "TRANSIT", "FIGHT"]) {
      const g = ctx.createGain(); g.gain.value = 0; g.connect(this.bus);
      this.slots[s] = { gain: g, voices: [], file: null };
    }
    return true;
  },
  applyVolume() {
    if (!this.bus || !sfx.ctx) return;
    this.bus.gain.setTargetAtTime(musicBusGainFor(SETTINGS.music),
      sfx.ctx.currentTime, 0.03);
  },
  // §1.4 lazy loading: fetch + decode once per file; a failure is
  // logged once and leaves the realm silent under the wind — music
  // is an enhancement layer and never blocks or retries louder.
  loadFile(file) {
    if (this.buffers.has(file)) return Promise.resolve(this.buffers.get(file));
    if (this.failed.has(file)) return Promise.resolve(null);
    if (this.loading.has(file)) return this.loading.get(file);
    const man = this.manifest();
    if (!man || !man.base) return Promise.resolve(null);
    const p = fetch(man.base + file).then((r) => {
      if (!r.ok) throw new Error("http " + r.status);
      return r.arrayBuffer();
    }).then((buf) => sfx.ctx.decodeAudioData(buf)).then((audio) => {
      this.buffers.set(file, audio); this.loading.delete(file);
      return audio;
    }).catch((e) => {
      this.failed.add(file); this.loading.delete(file);
      console.warn("music: loop unavailable (" + file + "): " + e.message);
      return null;
    });
    this.loading.set(file, p);
    return p;
  },
  curve(n, fn) {
    const a = new Float32Array(n);
    for (let i = 0; i < n; i++) a[i] = fn(n === 1 ? 0 : i / (n - 1));
    return a;
  },
  // Equal-power crossfade of a slot's voices to a new loop buffer
  // (or to silence when buf is null), over fadeS seconds (§1.2).
  crossfade(slot, file, buf, fadeS) {
    const ctx = sfx.ctx, t = ctx.currentTime;
    for (const v of slot.voices) {
      try {
        const peak = Math.max(0.0001, v.g.gain.value || 1);
        v.g.gain.cancelScheduledValues(t);
        v.g.gain.setValueCurveAtTime(
          this.curve(24, (x) => Math.cos(x * Math.PI / 2) * peak), t, fadeS);
        v.src.stop(t + fadeS + 0.15);
      } catch (e) { /* a voice already ended */ }
    }
    slot.voices = [];
    slot.file = file;
    if (buf) {
      const src = ctx.createBufferSource();
      src.buffer = buf; src.loop = true;
      const g = ctx.createGain(); g.gain.value = 0;
      src.connect(g); g.connect(slot.gain);
      g.gain.setValueCurveAtTime(
        this.curve(24, (x) => Math.sin(x * Math.PI / 2)), t, fadeS);
      src.start(t);
      slot.voices.push({ src, g });
    }
  },
  setSlotLevel(name, level, fadeS) {
    const slot = this.slots[name];
    if (!slot || !sfx.ctx) return;
    slot.gain.gain.setTargetAtTime(level, sfx.ctx.currentTime,
      Math.max(0.01, fadeS / 3));
  },
  playSlot(name, file, fadeS) {
    this.setSlotLevel(name, 1, fadeS);
    const slot = this.slots[name];
    if (slot.file === file && slot.voices.length) {
      this.curTrackId = musicStem(file); return;
    }
    if (this.buffers.has(file)) {
      this.crossfade(slot, file, this.buffers.get(file), fadeS);
      this.curTrackId = musicStem(file); return;
    }
    this.loadFile(file).then((buf) => {
      if (this.curState !== name) return; // the moment has moved on
      this.crossfade(slot, file, buf, fadeS);
      this.curTrackId = buf ? musicStem(file) : null;
    });
  },
  // BASE for a realm (§1.2/§1.4): Trust Fall is silence under the
  // wind (D-2); an unloaded loop sustains the outgoing loop at
  // -6 dB until the fetch lands, then the crossfade runs (D-6).
  playBase(realm, fadeS = MUSIC_XFADE_S) {
    this.baseRealm = realm;
    this.setSlotLevel("BASE", 1, fadeS);
    const slot = this.slots.BASE;
    const file = musicTrackForRealm(realm);
    if (!file) {
      this.basePending = null;
      this.crossfade(slot, null, null, fadeS);
      this.curTrackId = null; return;
    }
    if (slot.file === file && slot.voices.length) {
      this.curTrackId = musicStem(file); return;
    }
    if (this.buffers.has(file)) {
      this.basePending = null;
      this.crossfade(slot, file, this.buffers.get(file), fadeS);
      this.curTrackId = musicStem(file); return;
    }
    this.basePending = realm;
    if (slot.voices.length) {
      this.setSlotLevel("BASE", musicDbToGain(MUSIC_SUSTAIN_DB), 0.3);
    }
    this.loadFile(file).then((buf) => {
      if (this.basePending !== realm || this.curState !== "BASE") return;
      this.basePending = null;
      this.setSlotLevel("BASE", 1, 0.3);
      this.crossfade(slot, file, buf, MUSIC_XFADE_S);
      this.curTrackId = buf ? musicStem(file) : null;
    });
  },
  transition(want) {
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
  },
  // Per frame (from animate, beside battleStep): realm tracking,
  // the state machine, and the narration duck (§1.3 — the duck is a
  // gain stage over the whole bus, bound to the narration surface
  // as it stands: speakingId set, or the queue non-empty).
  tick() {
    if (!this.ensure()) return;
    if (!this.preloaded) {
      this.preloaded = true;
      const first = [musicTrackForRealm(state.realm),
        MUSIC_FIGHT_FILE, MUSIC_TRANSIT_FILE];
      for (const f of first) if (f) this.loadFile(f); // §1.4 preload set
    }
    if (state.realm !== this.curRealm) {
      this.curRealm = state.realm;
      if (this.curState === "BASE") this.playBase(state.realm);
      else this.baseRealm = state.realm;
    }
    const want = musicResolveState(battleOn, !!state.transit);
    if (want !== this.curState) this.transition(want);
    const active = (typeof narration !== "undefined") && !!narration &&
      (!!narration.speakingId ||
        (narration.queue && narration.queue.length > 0));
    const targetDb = musicDuckDbFor(active);
    if (targetDb !== this.duckDb) {
      this.duckDb = targetDb;
      const tc = (targetDb < 0 ? MUSIC_DUCK_ATTACK_S : MUSIC_DUCK_RELEASE_S) / 3;
      this.duck.gain.setTargetAtTime(musicDbToGain(targetDb),
        sfx.ctx.currentTime, Math.max(0.01, tc));
    }
  },
  // The probe surface (§1.1): every music claim a fixture may make
  // must be statable here. motif stays null until MW-3 lands.
  state() {
    return {
      state: this.curState, trackId: this.curTrackId,
      busGain: Math.round(musicBusGainFor(SETTINGS.music) * 10000) / 10000,
      duckDb: this.duckDb, motif: null,
    };
  },
};
function musicState() { return music.state(); }
function applyMusicVolume() { music.applyVolume(); }

