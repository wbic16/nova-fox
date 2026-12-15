// STANDINGS-RACE (EE 4508): PIN-SR-* — the b415 menu race, executed.
// Jenkins b415 failed "menu: confirming starts over": startNewGame()
// removes the NEW_GAME_KEYS from localStorage and reloads, but a
// standings writer firing in the removeItem -> unload window — the
// standing 5 s interval / syncHud calling recordStandings(), or a late
// saveGameNow() — resurrects "nova-phox-standings" with the old
// in-memory record, so the fresh boot loads the wiped best and keeps
// re-pinning it. The EE 4259 fix disarms every writer before the wipe:
// the startingOver flag (recordStandings no-ops; saveGameNow skips its
// standings write) plus zeroing the in-memory record first.
// These pins EXECUTE the race: they extract the tree's own LS,
// todayStr, standings + recordStandings, NEW_GAME_KEYS + startNewGame
// and saveGameNow VERBATIM from its game3.js and drive them against a
// Map-backed localStorage, scoring with the tree's own world.js
// totalScore. No source-presence checks: every pin is an outcome of
// running the code.
// FALSIFIER: if, after startNewGame() runs, any in-window writer call
// makes "nova-phox-standings" reappear in the store, or the in-memory
// record is not zeroed by the wipe, the race is open — PIN-SR-1/2/3
// fail. On the pre-fix baseline (pristine demo368) exactly that
// happens, and PIN-SR-1/2/3 must FAIL by name while the GUARD passes.
// runStandingsRace(gameUrl) reads one tree's game3.js (+ its world.js
// beside it) and returns { pins: [...] }. test3.mjs runs it on this
// tree (every pin must pass) and on pristine demo368 (the baseline of
// record). On demo368 the race pins (1-3) must FAIL by name and the
// GUARD must PASS.
import { readFileSync } from "node:fs";

const SAVE_STUBS = ["persistEco", "persistIdentity", "persistSnapshots", "persistDiscovery",
  "persistOutbox", "persistEcoOutbox", "persistIdeaOutbox", "persistChatOutbox",
  "saveBindings", "saveSettings", "saveCtlPrefs", "persistBar", "persistPod",
  "toast", "renderSaveState"];

export async function runStandingsRace(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);

  const slice = (from, to) => {
    const i = g.indexOf(from), j = i >= 0 ? g.indexOf(to, i) : -1;
    return i >= 0 && j > i ? g.slice(i, j + to.length) : null;
  };
  const fnSlice = (sig) => {
    const i = g.indexOf(sig);
    if (i < 0) return null;
    const j = g.indexOf("\n}", i);
    return j > i ? g.slice(i, j + 2) : null;
  };
  const blockSlice = (startMark, fnSig) => {
    const i = g.indexOf(startMark);
    if (i < 0) return null;
    const f = g.indexOf(fnSig, i);
    if (f < 0) return null;
    const j = g.indexOf("\n}", f);
    return j > f ? g.slice(i, j + 2) : null;
  };

  // EXTRACT-2 (EE 4875): a tree whose persistence machinery lives in
  // persistence.js (PERSIST-ENGINE) is driven through that engine — its
  // LS is persistStore(() => localStorage) and its record is
  // standingsStore.record; the pre-extraction shape is read as before.
  const lsSrc = slice("const LS = {", "\n};") || slice("const LS = persistStore(", ";");
  let engineSrc = "";
  try {
    const pj = readFileSync(new URL("./persistence.js", gameUrl), "utf8");
    const a = pj.indexOf("// PERSIST-ENGINE-BEGIN"), b = pj.indexOf("// PERSIST-ENGINE-END");
    if (a >= 0 && b > a) engineSrc = pj.slice(a, b).replace(/^export /gm, "");
  } catch (e) { engineSrc = ""; }
  const todaySrc = fnSlice("function todayStr()");
  const standingsSrc = blockSlice("const standings = LS.get(", "function recordStandings()") || blockSlice("const STANDINGS_KEY", "function recordStandings()");
  const keysSrc = blockSlice("const NEW_GAME_KEYS", "function startNewGame()");
  const saveSrc = fnSlice("function saveGameNow()");

  // --- the sandbox: the tree's real standings code, executed ----------
  const store = new Map();
  const localStorage = {
    getItem: (k) => (store.has(k) ? store.get(k) : null),
    setItem: (k, v) => store.set(k, String(v)),
    removeItem: (k) => store.delete(k),
  };
  let reloads = 0;
  const location = { reload: () => { reloads += 1; } };
  // 50 distinct far pocket pages at 25 each under the tree's own
  // totalScore — a live score worth resurrecting, above the pinned 999.
  const wal = [];
  for (let n = 0; n < 50; n += 1) wal.push({ op: "scroll", where: `pocket ${10 + n},${20 + n}` });
  const d = new Date();
  const today = `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, "0")}-${String(d.getDate()).padStart(2, "0")}`;
  const sub = { wal, dailyClaimed: new Set([today]) };
  const S = typeof W.totalScore === "function" ? W.totalScore(sub) : -1;
  // The old pinned record, as the b415 menu had it.
  store.set("nova-phox-standings", JSON.stringify({ best: 999, daily: { "2000-01-01": { claimed: true, score: 999 } } }));
  store.set("nova-phox-name", JSON.stringify("fox-9999"));

  let M = null, bootErr = "";
  if (lsSrc && todaySrc && standingsSrc && keysSrc && saveSrc && S >= 0) {
    try {
      const factory = new Function("localStorage", "location", "totalScore", "sub", ...SAVE_STUBS,
        [engineSrc, lsSrc, todaySrc, standingsSrc, keysSrc, saveSrc].join("\n") +
        "\n;return { standings, NEW_GAME_KEYS, recordStandings, startNewGame, saveGameNow," +
        " startingOver: () => (typeof startingOver !== \"undefined\" ? startingOver : typeof standingsStore !== \"undefined\" ? standingsStore.disarmed : undefined) };");
      M = factory(localStorage, location, W.totalScore, sub, ...SAVE_STUBS.map(() => () => {}));
    } catch (err) { bootErr = String((err && err.message) || err); }
  } else {
    bootErr = `extract: LS=${!!lsSrc} todayStr=${!!todaySrc} standings=${!!standingsSrc} keys=${!!keysSrc} save=${!!saveSrc} totalScore=${S}`;
  }

  // --- phase 1+2 (GUARD, both trees): the writer is real and armed,
  // and the wipe itself removes every key and reloads. ------------------
  let guard = false, guardNote = bootErr;
  if (M) {
    try {
      const booted = M.standings.best === 999;
      M.recordStandings();
      const stored = JSON.parse(store.get("nova-phox-standings") || "null");
      const writerArmed = booted && stored && stored.best === Math.max(999, S) && S > 999;
      M.startNewGame();
      const wiped = reloads === 1 && M.NEW_GAME_KEYS.every((k) => !store.has(k));
      guard = writerArmed && wiped;
      guardNote = `booted=${booted} storedBest=${stored && stored.best} liveScore=${S} reloads=${reloads} wiped=${wiped}`;
    } catch (err) { guardNote = String((err && err.message) || err); }
  }
  pin("PIN-SR-G (guard): boot loads the pinned record (best 999); the real recordStandings() executes and raises the stored best to the live totalScore (the writer is armed); startNewGame() then removes every NEW_GAME_KEY and reloads — the same on both trees", guard, guardNote);

  // --- phase 3: the wipe disarms the record (the fix's first half) ----
  let disarmed = false, disarmNote = bootErr;
  if (M) {
    try {
      disarmed = M.startingOver() === true && M.standings.best === 0 && Object.keys(M.standings.daily).length === 0;
      disarmNote = `flag=${M.startingOver()} memBest=${M.standings.best} dailyKeys=${Object.keys(M.standings.daily).length}`;
    } catch (err) { disarmNote = String((err && err.message) || err); }
  }
  pin("PIN-SR-1: startNewGame() disarms the record before the wipe — startingOver is set and the in-memory standings are zeroed (best 0, no daily entries), so no writer can carry the old record across", disarmed, disarmNote);

  // --- phase 4: THE RACE — the interval / syncHud writer, in-window ---
  let raceInterval = false, raceIntervalNote = bootErr;
  if (M) {
    try {
      M.recordStandings(); // the standing 5 s interval / syncHud writer fires in the removeItem -> unload window
      raceInterval = !store.has("nova-phox-standings") && M.standings.best === 0;
      raceIntervalNote = `keyAfter=${store.has("nova-phox-standings")} memBest=${M.standings.best}`;
    } catch (err) { raceIntervalNote = String((err && err.message) || err); }
  }
  pin("PIN-SR-2: THE RACE, interval writer — recordStandings() firing after startNewGame() (the removeItem -> unload window) does NOT resurrect nova-phox-standings and does not touch the zeroed record", raceInterval, raceIntervalNote);

  // --- phase 5: THE RACE — a late save, in-window ----------------------
  let raceSave = false, raceSaveNote = bootErr;
  if (M) {
    try {
      M.saveGameNow(); // a late save executes in the same window
      raceSave = !store.has("nova-phox-standings");
      raceSaveNote = `keyAfter=${store.has("nova-phox-standings")}`;
    } catch (err) { raceSaveNote = String((err && err.message) || err); }
  }
  pin("PIN-SR-3: THE RACE, late save — saveGameNow() executing after startNewGame() does NOT resurrect nova-phox-standings", raceSave, raceSaveNote);

  return { pins };
}
