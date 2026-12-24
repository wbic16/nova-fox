// Nova Fox - the Dragon of Light pins (EE 6250).
// Copyright (c) Phext, Inc.
//
//   node redesign/dragon-pins.mjs              the pins, on the current phext
//   node redesign/dragon-pins.mjs --mutants    and every mutant, each of which must fail its pin
//   node redesign/dragon-pins.mjs --game3 F    the pins on another assembled game3.js (fail-on-base)
//
// The pins run the code the assembled build carries: this file builds
// game3.js with redesign/assemble.py, lifts the dragon's components and
// the shipped playNote out of it, and drives them with a clock of its
// own. three.js is the build's own copy; it needs no canvas to pose a
// mesh. Nothing here opens a browser: the played check is Jenkins's.
import { spawnSync } from "node:child_process";
import { copyFileSync, mkdtempSync, readFileSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const REPO = dirname(dirname(fileURLToPath(import.meta.url)));
const EE_EPOCH_UNIX = 1795327200, DAY_MS = 86400000;
const NOTE_SCALE = [0, 2, 3, 5, 7, 8, 10, 12, 14, 15, 17];
const dayMs = (d) => EE_EPOCH_UNIX * 1000 + d * DAY_MS;

const scratch = mkdtempSync(join(tmpdir(), "nf-dragon-"));
process.on("exit", () => rmSync(scratch, { recursive: true, force: true }));
copyFileSync(join(REPO, "builds/demo369/assets/three.module.js"), join(scratch, "three.mjs"));
const THREE = await import(join(scratch, "three.mjs"));

// The build's own world, for the ground the ring stands on.
const built = spawnSync("python3", [join(REPO, "redesign/assemble.py"), REPO, scratch], { encoding: "utf8" });
if (built.status !== 0) { console.log("FAIL assemble.py\n" + built.stdout.slice(-800)); process.exit(1); }
copyFileSync(join(scratch, "world.js"), join(scratch, "world.mjs"));
const WORLD = await import(join(scratch, "world.mjs"));
await WORLD.kernels.init(Uint8Array.from(Buffer.from(
  readFileSync(join(scratch, "nova_core_b64.js"), "utf8").match(/"([A-Za-z0-9+/=]+)"/)[1], "base64")));

function assembledGame3() {
  const i = process.argv.indexOf("--game3");
  if (i > 0) return readFileSync(process.argv[i + 1], "utf8");
  return readFileSync(join(scratch, "game3.js"), "utf8");
}

// ---- lifting --------------------------------------------------------------
function between(src, from, to) {
  const a = src.indexOf(from), b = a < 0 ? -1 : src.indexOf(to, a + from.length);
  if (a < 0 || b < 0) throw new Error("not in the build: " + from.slice(0, 60));
  return src.slice(a, b);
}
const RULES = ["DRAGON_ARENA", "DRAGON_ROOST", "DRAGON_STORMS", "DRAGON_STORM_EDGE", "DRAGON_BEATS", "DRAGON_CYCLE", 
  "dragonDayIndex", "dragonPhrase", "dragonTarget", "dragonClock", "dragonJudge", "dragonHarmony", "dragonNewSong",
  "dragonBeginPass", "dragonVoices", "dragonCarried", "dragonHear", "dragonNote", "dragonScatter", "dragonEndPass",
  "dragonStormsFor", "dragonWaveAt", "dragonDiscord", "dragonTag", "dragonReadTag", "dragonLoadRecord", "dragonPartFor"];
function liftRules(src) {
  const body = between(src, "// ---------- the Dragon of Light (Heart Quest v10 section 5", "// ---------- the Dragon of Light, in the world");
  return new Function("EE_EPOCH_UNIX", `${body}\nreturn { ${RULES.join(", ")} };`)(EE_EPOCH_UNIX);
}

// A small world: enough of game3's own names for the glue to run, and a
// record of everything the glue did to them.
function world(src, { saved = null, at = dayMs(33) + 60000 } = {}) {
  const w = { ms: at, toasts: [], hurts: [], sounds: [], sent: [], store: { "nova-phox-dragon": saved }, logged: 0, guards: 0, chords: [], menu: false, ward: false };
  const node = () => {
    const n = { style: {}, children: [], textContent: "", parentNode: { insertBefore() {} } };
    n.appendChild = (c) => n.children.push(c);
    n.querySelector = (q) => (n[q] = n[q] || node());
    return n;
  };
  const nodes = {};
  const env = {
    THREE, EE_EPOCH_UNIX, NOTE_SCALE, MP_STALE_MS: 3000,
    LS: { get: (k, d) => w.store[k] ?? d, set: (k, v) => { w.store[k] = JSON.parse(JSON.stringify(v)); } },
    state: { realm: "nova", pos: { x: 8, y: 16, z: 8 }, yaw: 0, hp: 20, maxHp: 20, dead: false, transit: null, invulnUntil: 0,
      guideDone: true, realmSince: 0, notes: [], notesPlayed: 0, notesTimer: null },
    sub: { dragonKilled: false, setDragonKilled(v) { this.dragonKilled = !!v; w.logged++; },
      loginGuard: null, armLoginGuard(x, y) { this.loginGuard = { x, y, ticksLeft: 60 }; w.guards++; } },
    cellOfBlock: (b) => Math.floor(b / 2),
    mp: { connected: false, ws: { send: (t) => w.sent.push(JSON.parse(t)) }, selfId: null, roster: new Map(), seq: 0, lastSentAt: 0 },
    mpEncodeState: (seq, p, h, a) => JSON.stringify({ t: "s", seq, p, h, a }),
    sfx: { tone: (f) => w.sounds.push(f), humTone() {}, melody() {}, unlock() {}, pluck() {} },
    scene: new THREE.Scene(), heightAt: () => 15,
    toast: (t) => w.toasts.push(t), menuIsOpen: () => w.menu, startingOver: false, danceUntil: 0, syncHud() {}, flashPortal() {}, phoneUi131: () => false,
    hurtPlayer: (n, from, why) => { if (w.ward) return; w.hurts.push({ n, why, at: w.ms }); env.state.hp -= n; env.state.invulnUntil = w.ms + 1200; },
    $: (id) => (nodes[id] = nodes[id] || node()), document: { createElement: node },
    Date: { now: () => w.ms }, performance: { now: () => w.ms },
    guideNotify() {}, humNoteFoxAction() {}, banterFire() {}, banterSeqNotes: [], banterLastNoteAt: 0,
    setTimeout: () => 0, clearTimeout() {}, playChord: (c) => w.chords.push(c),
  };
  const parts = between(src, "// ---------- the Dragon of Light (Heart Quest v10 section 5", "function mpSpawnRing(") +
    between(src, "// ---------- the Dragon of Light, drawn", "function mpNameSprite(") +
    between(src, "function playNote(n) {", "\n// ---------- rifts: travel you walk through");
  const handles = between(src, "  dragonState: () =>", "  // EE 1037 handles");
  const names = Object.keys(env);
  Object.assign(w, env, new Function(...names,
    `"use strict";\n${parts}\nreturn { dragon, dragonStep, playNote, handles: {\n${handles}\n} };`)(...names.map((n) => env[n])));
  w.w = w;
  w.stand = (x, z) => { w.state.pos.x = -39.5 + x; w.state.pos.z = 47.5 + z; };
  w.tick = (dt = 20) => { w.ms += dt; w.dragonStep(w.ms, dt / 1000); };
  w.toCycle = () => { const c = w.dragon.phrase.beatMs * 20; w.ms = Math.ceil(w.ms / c) * c - 40; };
  return w;
}
// A fox who plays: it walks at walking speed to each still centre, and
// sounds its voice's number on each beat of the answer. `miss` leaves a
// note out; `still` keeps it where it stands.
function playPass(w, { miss = () => false, still = false, wrong = false } = {}) {
  const phrase = w.dragon.phrase, played = new Set();
  let x = w.state.pos.x + 39.5, z = w.state.pos.z - 47.5;
  const cycle = phrase.beatMs * 20, end = (Math.floor((w.ms + 60) / cycle) + 1) * cycle - 30;
  while (w.ms < end) {
    w.tick();
    const song = w.dragon.song;
    if (!song || song.sung) return;
    const passMs = w.ms % cycle;
    if (!still) {
      const next = w.dragon.storms.find((s) => passMs < s.meetMs + 450);
      if (next) {
        const d = Math.hypot(next.x - x, next.z - z), step = Math.min(d, 4.4 * 0.02);
        if (d > 0.01) { x += ((next.x - x) / d) * step; z += ((next.z - z) / d) * step; }
        w.stand(x, z);
      }
    }
    const b = Math.floor(passMs / phrase.beatMs) - 8;
    if (b >= 0 && b < 8 && song.pass >= 0 && !played.has(b)) {
      played.add(b);
      const n = phrase.parts[song.part][b];
      if (n && !miss(b)) w.playNote(wrong ? (n % 11) + 1 : n);
    }
  }
}

// ---- the pins ---------------------------------------------------------------
class Unmet extends Error {}
const must = (ok, what) => { if (!ok) throw new Unmet(what); };
const PINS = {
  "DAY-1 the day turns at Chicago's midnight, and Christmas is day 33": (src) => {
    const R = liftRules(src);
    must(R.dragonDayIndex(Date.parse("2026-12-25T00:00:00-06:00")) === 33, "Dec 25 is not day 33");
    must(R.dragonDayIndex(Date.parse("2026-12-24T23:59:59-06:00")) === 32, "the day turns before midnight");
    must(R.dragonDayIndex(Date.parse("2026-12-26T00:00:00-06:00")) === 34, "the day turns after midnight");
  },
  "PHRASE-1 one phrase a day: the same for everyone, new tomorrow, always playable": (src) => {
    const R = liftRules(src);
    let changed = 0;
    for (let d = 33; d < 433; d++) {
      const p = R.dragonPhrase(d);
      must(JSON.stringify(p) === JSON.stringify(R.dragonPhrase(d)), "two foxes hear two phrases");
      if (JSON.stringify(p.parts) !== JSON.stringify(R.dragonPhrase(d + 1).parts)) changed++;
      must((p.mask & 1) && p.notes >= 5 && p.notes <= 6, `day ${d}: the rhythm`);
      let n = 0;
      for (let b = 0; b < 8; b++) {
        const on = !!(p.mask & (1 << b)), v = p.parts.map((q) => q[b]);
        if (on) { n++; must(new Set(v).size === 4 && v.every((x) => x >= 1 && x <= 11), `day ${d} beat ${b}: the chord`); }
        else must(v.every((x) => x === 0), `day ${d} beat ${b}: a rest sounds`);
      }
      must(n === p.notes, `day ${d}: the count of notes`);
    }
    must(changed === 400, "a day repeats the day before");
  },
  "JUDGE-1 a note lands on its own beat with its own number, or it is sour": (src) => {
    const R = liftRules(src), p = R.dragonPhrase(33), t0 = R.dragonClock(p, dayMs(33)).answerAt + p.beatMs * 20;
    const n = p.parts[2][0], j = (ms, note) => R.dragonJudge(p, 2, t0 + ms, note);
    for (const ms of [0, 165, 345, -165]) must(j(ms, n).beat === 0 && j(ms, n).why === "", `a note ${ms} ms from its beat does not land`);
    must(j(-200, n).beat === -1 && j(-200, n).sour && j(-200, n).why === "time", "an early note lands");
    must(j(-1.0 * p.beatMs + 380, n).beat === -1 || p.beatMs < 760, "a note between two beats lands");
    must(j(0, (n % 11) + 1).why === "number", "a wrong number is called a wrong time");
    // A person needs about a fifth of a second, or a third, to answer a light.
    for (let d = 33; d < 63; d++) {
      const q = R.dragonPhrase(d), t = R.dragonClock(q, dayMs(d)).answerAt + q.beatMs * 20;
      for (let b = 0; b < 8; b++) for (const wait of [200, 330])
        if (q.parts[0][b]) must(R.dragonJudge(q, 0, t + b * q.beatMs + wait, q.parts[0][b]).beat === b, `day ${d}: a fox who waits for the light is late`);
    }
    must(j(0, (n % 11) + 1).sour, "a wrong number is not sour");
    const rest = p.parts[2].indexOf(0);
    must(j(rest * p.beatMs, n).sour, "a note on a rest is not sour");
    must(!j(-4 * p.beatMs, n).sour, "trying it over while he sings is held against the fox");
  },
  "HARMONY-1 notes landing together are worth more than notes alone": (src) => {
    const R = liftRules(src), p = R.dragonPhrase(33), m = p.mask;
    const h = [[m, 0, 0, 0], [m, m, 0, 0], [m, m, m, 0], [m, m, m, m]].map((v) => R.dragonHarmony(p, v) / p.notes);
    must(h.join() === "1,3,6,10", "the chord is worth " + h.join());
    must(R.dragonHarmony(p, [1, 0, 0, 0]) === 1 && R.dragonHarmony(p, [~m & 255, 0, 0, 0]) === 0, "a rest makes harmony");
  },
  "SOLO-1 a lone fox gathers its echoes and wins on the fifth faultless pass": (src) => {
    const w = world(src); w.stand(0, 0); w.tick(); w.toCycle();
    const bars = [];
    for (let i = 0; i < 5; i++) { playPass(w); w.tick(60); bars.push(w.dragon.song.bar / w.dragon.phrase.notes); }
    must(bars.join() === "1,4,10,20,30", "the bar went " + bars.join());
    must(w.dragon.song.sung && w.hurts.length === 0, "the song is not whole, or a storm struck");
  },
  "SOLO-2 one voice sung over and over is not enough": (src) => {
    const w = world(src); w.stand(0, 0); w.tick(); w.toCycle();
    for (let i = 0; i < 5; i++) { playPass(w, { miss: () => i > 0 }); w.tick(60); }
    must(!w.dragon.song.sung && w.dragon.song.bar < w.dragon.phrase.notes, "silence wins, or costs nothing");
  },
  "SOLO-3 wrong notes cost, and an unanswered phrase lets the song fade": (src) => {
    const R = liftRules(src), p = R.dragonPhrase(33);
    const s = R.dragonBeginPass(R.dragonNewSong(p), 7, 0, 1); s.own = p.mask; s.sour = 2;
    R.dragonEndPass(p, s);
    must(s.bar === p.notes - 4, "two sour notes took " + (p.notes - s.bar));
    s.bar = 100; R.dragonBeginPass(s, 8, 0, 1); s.echoes = [255, 255, 255, 255];
    const r = R.dragonEndPass(p, s);
    must(!r.answered && s.bar === 100 - Math.ceil(s.target / 10), "echoes win with no fox playing");
  },
  "STORM-1 the still centre is still at every moment, and nowhere else is": (src) => {
    const R = liftRules(src);
    for (let d = 33; d < 63; d++) for (let phase = 0; phase < 3; phase++) {
      const p = R.dragonPhrase(d);
      for (const s of R.dragonStormsFor(p, 1000 + d, phase)) {
        must(Math.hypot(s.x, s.z) < 6, "a still centre outside the ring");
        let off = 0;
        for (let t = -5000; t < 5000; t += 10) {
          must(R.dragonDiscord(s, s.x, s.z, s.meetMs + t) < 1e-9, "the still centre is struck");
          const th = s.angle + 0.4;
          off = Math.max(off, R.dragonDiscord(s, s.x + 4 * Math.cos(th), s.z + 4 * Math.sin(th), s.meetMs + t));
        }
        must(off > R.DRAGON_STORM_EDGE, "a fox off the line is safe");
        const along = [s.x - 4 * Math.sin(s.angle), s.z + 4 * Math.cos(s.angle)];
        let on = 0;
        for (let t = -5000; t < 5000; t += 10) on = Math.max(on, R.dragonDiscord(s, ...along, s.meetMs + t));
        must(s.axes === 2 ? on > R.DRAGON_STORM_EDGE : on < 1e-9, "the last third leaves more than one still point");
      }
    }
  },
  "STORM-2 every pass can be walked, and no pass can be stood through": (src) => {
    const R = liftRules(src);
    let stood = 0, passes = 0;
    for (let d = 33; d < 93; d++) {
      const p = R.dragonPhrase(d);
      for (let pass = 0; pass < 12; pass++) for (let phase = 1; phase < 3; phase++) {
        const [a, b] = R.dragonStormsFor(p, 5000 + pass, phase);
        let x = a.x, z = a.z, caught = false;
        for (let t = 0; t < p.beatMs * 20; t += 20) {
          if (t > a.meetMs + 450) {
            const dd = Math.hypot(b.x - x, b.z - z), k = Math.min(1, (4.4 * 0.02) / (dd || 1));
            x += (b.x - x) * k; z += (b.z - z) * k;
          }
          for (const s of [a, b]) {
            must(R.dragonDiscord(s, x, z, t) <= R.DRAGON_STORM_EDGE, `day ${d} pass ${pass}: a walking fox is caught`);
            if (R.dragonDiscord(s, a.x, a.z, t) > R.DRAGON_STORM_EDGE) caught = true;
          }
        }
        passes++; if (!caught) stood++;
      }
    }
    must(stood === 0, `${stood} of ${passes} passes can be stood through`);
  },
  "STORM-3 a storm hurts once, and scatters the line it catches": (src) => {
    const w = world(src); w.stand(0, 0); w.tick(); w.toCycle();
    playPass(w); w.tick(60);
    const bar = w.dragon.song.bar;
    const s0 = w.dragon.song.pass;
    const storm = w.dragon.storms[0], th = storm.angle;
    w.stand(storm.x + 4 * Math.cos(th), storm.z + 4 * Math.sin(th));
    playPass(w, { still: true });
    must(w.dragon.song.pass === s0 && w.hurts.length === 1 && w.hurts[0].n === 4, `struck ${w.hurts.length} times`);
    must(w.dragon.song.scattered && w.dragon.song.own === 0, "the line is not scattered");
    const part = w.dragon.song.part; w.tick(60);
    must(w.dragon.song.echoes[part] === 0 && w.dragon.song.bar <= bar, "a scattered line leaves an echo, or fills the bar");
  },
  "STORM-4 the dash's breath carries a fox through a wave": (src) => {
    const w = world(src); w.stand(0, 0); w.tick(); w.toCycle(); playPass(w); w.tick(60);
    const s = w.dragon.storms[0];
    w.stand(s.x + 4 * Math.cos(s.angle), s.z + 4 * Math.sin(s.angle));
    w.state.invulnUntil = Infinity;
    playPass(w, { still: true });
    must(w.hurts.length === 0 && !w.dragon.song.scattered, "an untouchable fox is struck");
  },
  "STORM-5 no wave begins on top of a fox, and one who is not singing meets none": (src) => {
    const R = liftRules(src);
    let soon = 0, hits = 0;
    for (let d = 33; d < 53; d++) for (let phase = 0; phase < 3; phase++) for (let k = 0; k < 24; k++) {
      const p = R.dragonPhrase(d), [s] = R.dragonStormsFor(p, 2000 + d, phase);
      const r = 13 * Math.sqrt((k + 0.5) / 24), a = k * 2.4, x = r * Math.cos(a), z = r * Math.sin(a);
      let from = null;
      for (let t = 0; t < p.beatMs * 20; t += 20) {
        if (from === null && R.dragonWaveAt(s, t) !== null) from = t;
        if (R.dragonDiscord(s, x, z, t) > R.DRAGON_STORM_EDGE) { hits++; if (t - from < 500) soon++; break; }
      }
    }
    must(hits > 500 && soon === 0, `${soon} of ${hits} blows land within half a second of the wave's start`);
    const w = world(src); w.stand(3, 3); w.tick(); w.toCycle();
    for (let i = 0; i < 4; i++) { playPass(w, { still: true, miss: () => true }); w.tick(60); }
    must(w.hurts.length === 0 && w.dragon.storms.length === 0, "a storm strikes a fox who has not sung");
    playPass(w, { still: true }); w.tick(60);
    must(w.dragon.storms.length > 0, "a singing fox meets no storm");
    w.menu = true; w.stand(12, 0); playPass(w, { still: true });
    must(w.hurts.length === 0, "a storm strikes through the menu");
  },
  "STORM-6 a blow that is turned aside scatters nothing": (src) => {
    const w = world(src); w.stand(0, 0); w.tick(); w.toCycle(); playPass(w); w.tick(60);
    const s = w.dragon.storms[0]; w.ward = true;
    w.stand(s.x + 4 * Math.cos(s.angle), s.z + 4 * Math.sin(s.angle));
    playPass(w, { still: true });
    must(w.dragon.struck[0] && !w.dragon.song.scattered && w.dragon.song.own === w.dragon.phrase.mask, "a warded fox loses its line");
  },
  "ROOM-1 the song crosses the room whole, and nothing else is taken for it": (src) => {
    const R = liftRules(src);
    const t = R.dragonReadTag(R.dragonTag(33, 118000123, [255, 1, 0, 129]));
    must(t && t.day === 33 && t.pass === 118000123 && t.voices.join() === "255,1,0,129", "the tag does not survive the trip");
    for (const bad of ["", "dance", "strike", null, 7, "drg1:33:5:ff", "drg1:33:5:fffffffff", "drg1:x:5:ffffffff", "drg1:33:-5:ffffffff"])
      must(R.dragonReadTag(bad) === null, "taken for a song: " + bad);
  },
  "ROOM-2 foxes together take different voices, and fill the bar sooner": (src) => {
    const R = liftRules(src), p = R.dragonPhrase(33);
    for (const n of [2, 4]) {
      const foxes = Array.from({ length: n }, () => R.dragonNewSong(p));
      let pass = 0;
      for (; pass < 5 && !foxes[0].sung; pass++) {
        foxes.forEach((s, i) => R.dragonBeginPass(s, pass, i, n));
        must(new Set(foxes.map((s) => s.part)).size === n, "two foxes share a voice");
        foxes.forEach((s) => { s.own = p.mask; });
        foxes.forEach((s) => foxes.forEach((o) => { if (o !== s) R.dragonHear(s, pass, R.dragonCarried(p, o)); }));
        foxes.forEach((s) => R.dragonEndPass(p, s));
        must(new Set(foxes.map((s) => s.bar)).size === 1, "two foxes see two bars");
      }
      must(foxes[0].sung && pass === (n === 4 ? 3 : 4), `${n} foxes took ${pass} passes`);
    }
  },
  "ROOM-3 a fox tells only its own voices, and stale words are not heard": (src) => {
    const R = liftRules(src), p = R.dragonPhrase(33);
    const s = R.dragonBeginPass(R.dragonNewSong(p), 9, 0, 1);
    must(R.dragonHear(s, 9, [0, 0, 255, 0]) && R.dragonVoices(p, s)[2] === p.mask, "a friend is not heard");
    must(R.dragonCarried(p, s).every((m) => m === 0), "a fox repeats what it heard");
    must(!R.dragonHear(s, 5, [255, 255, 255, 255]), "an old pass is heard");
  },
  "ROOM-4 in the ring the glue speaks to the room and hears it": (src) => {
    const w = world(src); w.mp.connected = true; w.mp.selfId = "a";
    const friend = { id: "b", lastSeen: 0, samples: [] };
    w.mp.roster.set("b", friend);
    w.stand(0, 0);
    const near = (a) => { friend.lastSeen = w.ms; friend.samples = [{ at: w.ms, p: [-39, 16, 48], h: 0, a }]; };
    near(""); w.tick(); w.toCycle(); near(""); w.tick(60);
    const { song, phrase } = w.dragon;
    near(`drg1:${phrase.day}:${song.pass}:` + "ffffffff"); w.tick();
    must((song.heard[song.pass] || []).join() === "255,255,255,255", "the friend's voices are not heard");
    near(`drg1:${phrase.day + 1}:${song.pass + 1}:` + "ffffffff"); w.tick();
    must(!song.heard[song.pass + 1], "another day's song is heard");
    for (let i = 0; i < 100; i++) { near(""); w.tick(); }
    const said = w.sent.filter((m) => /^drg1:33:\d+:[0-9a-f]{8}$/.test(m.a));
    must(said.length >= 7 && said.length <= 10, `spoke ${said.length} times in two seconds`);
  },
  "GROUND-1 a fox can walk the ring: no tree, stone, water or cliff in the way": (src) => {
    const { DRAGON_ARENA: at, DRAGON_ROOST: roost } = liftRules(src), W = WORLD, chunks = new Map();
    const sub = new W.Subspace();
    const block = (x, y, z) => {
      const cx = Math.floor(x / W.CHUNK), cz = Math.floor(z / W.CHUNK), key = cx + "," + cz;
      if (!chunks.has(key)) chunks.set(key, W.genChunk(sub, at.realm, cx, cz));
      return W.chunkBlock(chunks.get(key), x - cx * W.CHUNK, y, z - cz * W.CHUNK);
    };
    const taken = (cx, cz, r) => {
      let n = 0;
      for (let x = -r; x <= r; x++) for (let z = -r; z <= r; z++) {
        if (Math.hypot(x, z) > r) continue;
        const h = W.heightAt(at.realm, cx + x, cz + z);
        if (block(cx + x, h + 1, cz + z) || block(cx + x, h + 2, cz + z) || block(cx + x, h + 3, cz + z) ||
          W.waterSurfaceY(at.realm, cx + x, cz + z) != null || W.inDungeon(cx + x, cz + z)) n++;
      }
      return n;
    };
    must(taken(at.x, at.z, 8) === 0, `${taken(at.x, at.z, 8)} columns stand where the still lights fall`);
    must(taken(at.x, at.z, at.r) <= 1, `${taken(at.x, at.z, at.r)} columns stand in the ring`);
    must(taken(roost.x, roost.z, 5) === 0, "the dragon sits in a tree");
    for (let x = -at.r; x <= at.r; x++) for (let z = -at.r; z <= at.r; z++) {
      const h = W.heightAt(at.realm, at.x + x, at.z + z);
      must(Math.abs(h - W.heightAt(at.realm, at.x + x + 1, at.z + z)) <= 1 &&
        Math.abs(h - W.heightAt(at.realm, at.x + x, at.z + z + 1)) <= 1, "a cliff in the ring");
    }
  },
  "WORLD-1 there is no dragon before Christmas Day, and none in another realm": (src) => {
    const w = world(src, { at: dayMs(33) - 60000 }); w.stand(0, 0); w.state.realmSince = -1e15;
    for (let i = 0; i < 50; i++) w.tick();
    must(!w.dragon.view && !w.dragon.song && w.toasts.length === 0, "it came early");
    for (let i = 0; i < 70; i++) w.tick(1000);
    must(w.dragon.view && w.dragon.song, "it did not come");
    w.state.realm = "ashfall"; w.tick();
    must(!w.dragon.view.root.visible && !w.dragon.song && !w.handles.dragonState().singing, "it followed the fox");
  },
  "WORLD-2 in the ring three notes open no rift; outside it they still do": (src) => {
    const w = world(src); w.tick();
    for (const n of [1, 4, 9]) w.playNote(n);
    must(w.chords.length === 1 && w.chords[0].join() === "1,4,9", "a tune outside the ring is lost");
    w.stand(0, 0); w.tick();
    for (const n of [1, 4, 9]) w.playNote(n);
    must(w.chords.length === 1 && w.state.notes.length === 0, "the song opens a rift");
  },
  "WORLD-8 a step on W, or a flute on its way, is not a wrong note": (src) => {
    const w = world(src); w.stand(0, 0); w.tick(); w.toCycle(); w.tick(60);
    const { song, phrase } = w.dragon, cycle = phrase.beatMs * 20;
    const at = (beat) => { w.ms = Math.floor(w.ms / cycle) * cycle + Math.round((8 + beat) * phrase.beatMs); };
    at(0.5); w.playNote(2);
    must(song.sour === 0, "a step is sour");
    w.playNote(9); must(song.sour === 1, "a wrong number is not sour");
    w.state.flute = {}; w.playNote(9); must(song.sour === 1, "a sliding flute is sour");
    song.part = phrase.parts.findIndex((p) => p[0] === 2 || p.includes(2));
    const b = song.part < 0 ? 0 : phrase.parts[song.part].indexOf(2);
    song.part = Math.max(0, song.part); at(b); w.playNote(phrase.parts[song.part][b]);
    must(song.own === 1 << b, "a flute, or a 2, cannot land its beat");
  },
  "WORLD-3 the win is kept: the flag, one log line, one day, and still there next time": (src) => {
    const w = world(src); w.stand(0, 0); w.tick(); w.toCycle(); w.state.hp = 7;
    for (let i = 0; i < 5; i++) { playPass(w); w.tick(60); }
    must(w.sub.dragonKilled && w.logged === 1 && w.state.hp === 20, "the flag, the log, or the hearts");
    must(JSON.stringify(w.store["nova-phox-dragon"].days) === '{"33":5}', "the day is not recorded");
    const again = world(src, { saved: w.store["nova-phox-dragon"], at: dayMs(40) });
    must(again.sub.dragonKilled && again.logged === 0, "a reload forgets it, or logs it twice");
    must(!world(src, { saved: { days: { x: 1, 33: "5" } } }).sub.dragonKilled, "a broken record counts as a win");
  },
  "WORLD-4 a summoned dragon can be beaten and changes nothing": (src) => {
    const w = world(src, { at: dayMs(30) }); w.stand(0, 0);
    must(w.handles.dragonSummon(33) === 33, "it does not answer the summons");
    w.tick(); w.toCycle();
    for (let i = 0; i < 5; i++) { playPass(w); w.tick(60); }
    must(w.dragon.song.sung, "the rehearsal cannot be won");
    must(!w.sub.dragonKilled && w.logged === 0 && w.store["nova-phox-dragon"] === null, "a rehearsal is written down");
  },
  "WORLD-5 a fox who steps out keeps its song; one gone half a minute does not": (src) => {
    const w = world(src); w.stand(0, 0); w.tick(); w.toCycle(); playPass(w); w.tick(60);
    const song = w.dragon.song;
    w.stand(40, 0); w.tick(); w.tick(9000); w.stand(0, 0); w.tick();
    must(w.dragon.song === song && song.bar > 0, "a step outside loses the song");
    w.stand(40, 0); w.tick(); w.tick(31000); w.stand(0, 0); w.tick();
    must(w.dragon.song !== song && w.dragon.song.bar === 0, "the song waits for ever");
  },
  "WORLD-9 a finished pass is never lost: at the ring's edge, at midnight, or while the page sleeps": (src) => {
    let w = world(src); w.stand(0, 0); w.tick(); w.toCycle(); playPass(w); w.tick(60);
    const N = w.dragon.phrase.notes, breathe = () => { while (w.dragon.song.own !== w.dragon.phrase.mask || (w.ms % (w.dragon.phrase.beatMs * 20)) < w.dragon.phrase.beatMs * 16.5) w.tick(); };
    // Sing by hand up to the breath, step over the edge, and come back in the next phrase.
    const line = () => {
      const p = w.dragon.phrase, cycle = p.beatMs * 20;
      for (let b = 0; b < 8; b++) { w.ms = Math.floor(w.ms / cycle) * cycle + (8 + b) * p.beatMs; w.state.invulnUntil = Infinity; if (p.parts[w.dragon.song.part][b]) w.playNote(p.parts[w.dragon.song.part][b]); }
    };
    line(); breathe(); must(w.dragon.song.bar === N, "the bar before the step");
    w.stand(40, 0); w.tick(); w.toCycle(); w.tick(300); w.stand(0, 0); w.tick();
    must(w.dragon.song.bar === 4 * N, "a step outside in the breath loses the pass");
    line(); breathe();
    const pass = w.dragon.song.pass; w.stand(40, 0); w.tick(); w.stand(0, 0); w.tick();
    must(w.dragon.song.pass === pass, "a step out and back drops the pass");
    // The page sleeps through two phrases and wakes in the middle of a third.
    w.ms += w.dragon.phrase.beatMs * 50; w.tick();
    must(w.dragon.song.pass === -1 && w.dragon.song.bar === 10 * N, "a sleeper wakes inside a phrase, or loses its last pass");
    // A song begun a minute before midnight is finished as that day's.
    w = world(src, { at: dayMs(34) - 60000 }); w.stand(0, 0); w.tick(); w.toCycle();
    for (let i = 0; i < 5; i++) { playPass(w); w.tick(60); }
    must(w.ms > dayMs(34) && w.dragon.song.sung && w.store["nova-phox-dragon"].days[33] === 5, "midnight ends a song");
  },
  "WORLD-10 the record is the fox's own, and no other tab, or new game, spoils it": (src) => {
    let w = world(src); w.mp.connected = true; w.mp.selfId = "a";
    const friend = { id: "b", lastSeen: 0, samples: [] }; w.mp.roster.set("b", friend);
    w.stand(0, 0); w.tick(); w.toCycle();
    const loud = () => { friend.lastSeen = w.ms; friend.samples = [{ at: w.ms, p: [-39, 16, 48], h: 0, a: `drg1:33:${w.dragon.song.pass}:ffffffff` }]; };
    for (let i = 0; i < 6000 && !w.dragon.song.sung; i++) { loud(); w.tick(); }
    must(w.dragon.song.sung && !w.store["nova-phox-dragon"].days[33] && !w.sub.dragonKilled, "a fox who sang nothing keeps the day");
    w = world(src, { saved: { days: { 33: 5 } }, at: dayMs(35) + 60000 });
    w.store["nova-phox-dragon"] = { days: { 33: 5, 34: 6 } };
    w.stand(0, 0); w.tick();
    must(JSON.stringify(w.store["nova-phox-dragon"].days) === '{"33":5,"34":6}', "an old tab forgets a win");
    must(/dragon: dragonRecord,/.test(src) && /LS\.set\(DRAGON_LS_KEY, dragonLoadRecord\(data\.dragon \|\| null\)\)/.test(src), "a saved copy leaves the days behind");
    must(/function persistDragon\(\) \{\s*if \(startingOver\) return;/.test(src), "a late save brings back what a new game wiped");
  },
  "WORLD-6 the word is given when nothing else is, and again until the fox has come": (src) => {
    const w = world(src, { at: dayMs(33) + 3600000 }); w.state.realmSince = w.ms; w.state.guideDone = false;
    for (let i = 0; i < 60; i++) w.tick(1000);
    must(w.toasts.length === 0, "it speaks over the guide");
    w.state.guideDone = true; w.state.splash = true;
    for (let i = 0; i < 60; i++) w.tick(1000);
    must(w.toasts.length === 0, "it speaks to the title screen");
    w.state.splash = false; w.menu = true; w.tick(1000); w.menu = false;
    for (let i = 0; i < 15; i++) w.tick(1000);
    must(w.toasts.length === 0, "it speaks at once");
    for (let i = 0; i < 60; i++) w.tick(1000);
    must(w.toasts.length === 1, `spoke ${w.toasts.length} times in a minute`);
    for (let i = 0; i < 600; i++) w.tick(1000);
    must(w.toasts.length === 2, "a fox who missed it is not told again");
    w.stand(0, 0); w.tick(); w.stand(60, 0); w.toasts.length = 0;
    for (let i = 0; i < 1300; i++) w.tick(1000);
    must(w.toasts.length === 0, "a fox who has come is still called");
  },
  "WORLD-7 nothing hunts a fox while it sings, and the calm ends with the song": (src) => {
    const w = world(src), g = () => w.sub.loginGuard; w.tick();
    must(g() === null, "a fox outside the ring is guarded");
    w.stand(0, 0); w.tick(); w.toCycle();
    must(g() && g().x === -20 && g().y === 23, "no guard over the ring");
    // The world's tick wears the guard down; half a minute wears it out.
    for (let i = 0; i < 4; i++) { playPass(w); g().ticksLeft -= 30; w.tick(60); }
    must(g().ticksLeft === 60 && w.guards === 1, `the guard wears out, or was raised ${w.guards} times`);
    w.sub.loginGuard = null; w.tick();
    must(g() && w.guards === 2, "a lost guard is not raised again");
    playPass(w); w.tick(60); g().ticksLeft = 9; w.tick(60);
    must(w.dragon.song.sung && g().ticksLeft === 9, "the guard outlasts the song");
  },
  "VIEW-1 what is drawn is what is judged": (src) => {
    const w = world(src); w.stand(0, 0); w.tick(); w.toCycle(); playPass(w); w.tick(60);
    const cycle = w.dragon.phrase.beatMs * 20, s = w.dragon.storms[0], slot = w.dragon.view.storms[0];
    w.state.invulnUntil = Infinity;
    w.ms = Math.floor(w.ms / cycle) * cycle + Math.round(s.meetMs) - 2000; w.tick();
    const wave = slot.waves[0], mid = slot.still[4];
    must(wave.visible && slot.waves[1].visible && !slot.waves[2].visible && mid.visible, "the storm is not drawn");
    const R = liftRules(src), at = (m) => R.dragonDiscord(s, m.position.x + 39.5, m.position.z - 47.5, w.ms % cycle);
    must(at(wave) > 0.95 && at(slot.waves[1]) > 0.95, "a wave is drawn where it is not");
    must(wave.position.distanceTo(slot.waves[1].position) > 4, "both waves are drawn in one place");
    must(at(mid) < 1e-9, "the still light is drawn where it is not");
    const edge = (d) => R.dragonDiscord(s, wave.position.x + 39.5 + Math.cos(s.angle) * d, wave.position.z - 47.5 + Math.sin(s.angle) * d, w.ms % cycle);
    must(Math.abs(edge(wave.scale.x / 2) - R.DRAGON_STORM_EDGE) < 0.02, "a wave is drawn thicker or thinner than it strikes");
  },
  "HOOKS-1 the shipped code calls the dragon where it should": (src) => {
    const step = between(src, "function animate() {", "\nlet warpLevelNow");
    must(step.indexOf("mpStep(now, dt);") < step.indexOf("dragonStep(now, dt);"), "animate does not step it after the room");
    must(/const NEW_GAME_KEYS = \[[^\]]*"nova-phox-dragon"/.test(src), "a new game keeps the old dragon");
    must(/Math\.min\(musicDuckDbFor\(active\),\s*typeof dragonMusicDb === "function" \? dragonMusicDb\(\) : 0\)/.test(src), "the realm's music plays over the song");
  },
};
function runPins(src, only = "") {
  const out = {};
  for (const [name, pin] of Object.entries(PINS)) {
    if (!name.startsWith(only)) continue;
    try { pin(src); out[name] = null; } catch (e) { out[name] = e instanceof Unmet ? e.message : `${e.name}: ${e.message}`; }
  }
  return out;
}

// ---- the mutants: one behaviour broken at a time, and the pin that must see it ------
const MUTANTS = [
  ["DAY-1", "(nowMs / 1000 - EE_EPOCH_UNIX) / DRAGON_DAY_S", "(nowMs / 1000 - EE_EPOCH_UNIX + 420) / DRAGON_DAY_S"],
  ["PHRASE-1", "dragonRng(Math.imul(day + 1, 0x9E3779B1))", "dragonRng(7)"],
  ["PHRASE-1", "parts[v].push(on ? DRAGON_CHORDS[c][v] : 0)", "parts[v].push(DRAGON_CHORDS[c][v])"],
  ["JUDGE-1", "off >= -DRAGON_EARLY_MS && ", ""],
  ["JUDGE-1", "DRAGON_LATE_MS = 350", "DRAGON_LATE_MS = 170"],
  ["JUDGE-1", "timed && phrase.parts[part][b] === note", "timed"],
  ["HARMONY-1", "pts += DRAGON_CHORD_PTS[n];", "pts += n;"],
  ["SOLO-1", "if (alone > 0) song.echoes[song.part] = song.own;", ""],
  ["SOLO-1", "if (dragonBits(echoes[v]) < dragonBits(echoes[best])) best = v;", ""],
  ["SOLO-2", "else gain = -Math.min(song.bar, Math.ceil(song.target / 10));", ""],
  ["SOLO-3", " - DRAGON_SOUR_PTS * song.sour", ""],
  ["SOLO-3", "const answered = alone > 0 || !!(other && other.some((m) => m));", "const answered = true;"],
  ["STORM-1", "g(u - s) - g(u + s)", "g(u - s) + g(u + s)"],
  ["STORM-1", "a < storm.axes", "a < 1"],
  ["STORM-2", "if (i) at += Math.PI * (0.6 + 0.3 * rnd());", ""],
  ["STORM-3", "    if (state.hp < hp) dragonScatter(dragon.song);", ""],
  ["STORM-3", "    dragon.struck[i] = true;\n", ""],
  ["STORM-4", " || now < state.invulnUntil) return;", ") return;"],
  ["ROOM-1", "([0-9a-f]{8})$/", "([0-9a-f]{8})/"],
  ["ROOM-2", "if (foxes > 1) return ([0, 2, 1, 3][rank % 4] + pass) % 4;", ""],
  ["ROOM-3", "if (Math.abs(pass - song.pass) > 1) return false;", ""],
  ["ROOM-3", "return [0, 1, 2, 3].map((v) => (v === song.part ? song.own : song.echoes[v]) & phrase.mask);", "return dragonVoices(phrase, song);"],
  ["ROOM-4", "word.day === dragon.phrase.day", "true"],
  ["ROOM-4", "      dragonSpeak(now);\n", ""],
  ["GROUND-1", 'realm: "nova", x: -40, z: 47,', 'realm: "nova", x: -36, z: 4,'],
  ["GROUND-1", "DRAGON_ROOST = { x: -40, z: 29 }", "DRAGON_ROOST = { x: -36, z: 2 }"],
  ["WORLD-1", "return d >= DRAGON_FIRST_DAY ? d : null;", "return d;"],
  ["WORLD-1", "day !== null && state.realm === DRAGON_ARENA.realm", "day !== null"],
  ["WORLD-2", "  if (dragonHearsNote(n)) { guideNotify(\"note\"); return; }", ""],
  ["WORLD-2", "if (!dragonSinging()) return false;", "if (!dragonSinging()) return !!dragon.phrase;"],
  ["WORLD-3", "if (Object.keys(dragonRecord.days).length) sub.dragonKilled = true;", ""],
  ["STORM-5", "DRAGON_STORM_REACH = 24", "DRAGON_STORM_REACH = 18"],
  ["STORM-5", "dragon.storms = tried ? ", "dragon.storms = true ? "],
  ["STORM-5", "  if (menuIsOpen()) return;\n  const x", "  const x"],
  ["STORM-6", "if (state.hp < hp) dragonScatter", "dragonScatter"],
  ["WORLD-9", "    if (dragon.leftBeat >= DRAGON_BEATS * 2) dragonClosePass();\n", ""],
  ["WORLD-9", "    if (clock.pass - song.pass > 1) song.pass = -1;", ""],
  ["WORLD-9", "dragon.phrase.day !== day && !midSong", "dragon.phrase.day !== day"],
  ["WORLD-10", "const own = dragon.song.echoes.some((m) => m);", "const own = true;"],
  ["WORLD-10", "{ ...dragonLoadRecord(LS.get(DRAGON_LS_KEY, null)).days, ...dragonRecord.days }", "dragonRecord.days"],
  ["WORLD-10", "    dragon: dragonRecord,\n", ""],
  ["WORLD-3", "    if (!sub.dragonKilled) sub.setDragonKilled(true);\n", ""],
  ["WORLD-4", "if (dragon.summoned === null && !dragonRecord.days[day])", "if (!dragonRecord.days[day])"],
  ["WORLD-5", "if (dragon.song && now - dragon.awayAt > DRAGON_AWAY_MS) dragon.song = null;", ""],
  ["WORLD-6", "!state.guideDone || state.dead", "state.dead"],
  ["WORLD-6", "state.transit || state.splash || menuIsOpen()", "state.transit || menuIsOpen()"],
  ["WORLD-6", "if (dragonRecord.told === day || ", "if ("],
  ["WORLD-6", " || now - dragon.toldAt < DRAGON_AGAIN_MS) return;", ") return;"],
  ["WORLD-8", "n === 2 || !!state.flute", "!!state.flute"],
  ["WORLD-8", "n === 2 || !!state.flute", "n === 2"],
  ["WORLD-8", "Date.now(), n).beat < 0) return true;", "Date.now(), n).beat < 9) return true;"],
  ["WORLD-7", "    dragonCalm();\n", ""],
  ["WORLD-7", "g.ticksLeft = dragon.guardTicks;", "return;"],
  ["VIEW-1", "u = i % 2 ? -s : s;", "u = i % 2 ? -s : -s;"],
  ["VIEW-1", "return 2 * storm.width * Math.sqrt(-2 * Math.log(DRAGON_STORM_EDGE));", "return storm.width;"],
  ["HOOKS-1", "  dragonStep(now, dt); // the Dragon", "  // the Dragon"],
  ["HOOKS-1", "  \"nova-phox-dragon\",", ""],
  ["HOOKS-1", "? dragonMusicDb() : 0)", "? 0 : 0)"],
];

const src = assembledGame3();
let failed = 0;
for (const [name, why] of Object.entries(runPins(src))) {
  if (why) failed++;
  console.log(why ? `FAIL ${name} -- ${why}` : `PASS ${name}`);
}
console.log(`DRAGON-PINS ${Object.keys(PINS).length - failed} passed, ${failed} failed`);
if (process.argv.includes("--mutants")) {
  let lived = 0;
  for (const [pin, from, to] of MUTANTS) {
    const once = src.split(from).length === 2;
    const why = once ? Object.values(runPins(src.replace(from, () => to), pin + " "))[0] : null;
    if (!why) lived++;
    console.log(`${why ? "KILLED" : "LIVED "} ${pin}: ${JSON.stringify(from.trim().slice(0, 70))}${once ? why ? ` -- ${why}` : "" : " -- the text is not in the build exactly once"}`);
  }
  console.log(`DRAGON-MUTANTS ${MUTANTS.length - lived} killed, ${lived} lived`);
  failed += lived;
}
process.exit(failed ? 1 : 0);
