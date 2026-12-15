// EXTRACT-2 (EE 4875): Persistence (E7) -> the engine boundary. Engine
// extraction step 2 (ENGINE-EXTRACTION item 2). persistence.js already
// held the pure snapshot index + discovery record; the machinery the glue
// kept in game3.js — the JSON store (LS), the race-safe standings record
// (the EE 4259 fix PIN-SR guards), the start-over wipe and the save-copy
// restore — moves behind persistence.js's PERSIST-ENGINE block. The game
// keeps its facts as parameters: the keys, NEW_GAME_KEYS, the fresh
// standings record and how a score is recorded, and SAVE_RESTORE_PLAN
// (what a save copy restores, in order).
//
// extract2Pins(treeUrl, refUrl) EXECUTES the persistence path of one tree:
// the engine directly, the tree's own glue extracted verbatim from its
// game3.js and run against a Map-backed localStorage, and a save round
// trip (saveFileContents -> loadLocalSave). refUrl is the pre-extraction
// tree of record (demo368): the save-load parity pin runs the reference's
// own loadLocalSave on the same copies and requires the same store, key
// for key, in the same write order. This tree passes PIN-EX2-1..4; on
// demo368 they FAIL by name (no engine, glue not routed); the guard
// PIN-EX2-G (the store's semantics and a v3 copy's load) passes on both.
import { readFileSync, existsSync } from "node:fs";

function sources(treeUrl) {
  const g = readFileSync(new URL("game3.js", treeUrl), "utf8");
  const pj = existsSync(new URL("persistence.js", treeUrl)) ? readFileSync(new URL("persistence.js", treeUrl), "utf8") : "";
  const slice = (from, to) => { const i = g.indexOf(from), j = i >= 0 ? g.indexOf(to, i) : -1; return i >= 0 && j > i ? g.slice(i, j + to.length) : null; };
  const fnSlice = (sig) => { const i = g.indexOf(sig); if (i < 0) return null; const j = g.indexOf("\n}", i); return j > i ? g.slice(i, j + 2) : null; };
  const a = pj.indexOf("// PERSIST-ENGINE-BEGIN"), b = pj.indexOf("// PERSIST-ENGINE-END");
  return {
    g, pj,
    engine: a >= 0 && b > a ? pj.slice(a, b).replace(/^export /gm, "") : "",
    ls: slice("const LS = {", "\n};") || slice("const LS = persistStore(", ";"),
    plan: slice("const SAVE_RESTORE_PLAN = [", "\n];"),
    stdKey: slice("const STANDINGS_KEY", ";"),
    load: fnSlice("function loadLocalSave(file)"),
    save: fnSlice("function saveFileContents()"),
  };
}

function mapStorage(opts = {}) {
  const store = new Map(), log = [];
  const ls = {
    getItem: (k) => { if (opts.throwGet) throw new Error("SecurityError"); return store.has(k) ? store.get(k) : null; },
    setItem: (k, v) => { if (opts.throwSet) throw new Error("QuotaExceeded"); log.push(k); store.set(k, String(v)); },
    removeItem: (k) => { if (opts.throwRemove && opts.throwRemove.includes(k)) throw new Error("refused"); store.delete(k); },
  };
  return { store, log, ls };
}

// Run one tree's loadLocalSave on a copy: returns the store, the write
// order, reloads and the note — the whole observable outcome.
function runLoad(S, copyText, opts = {}) {
  const { store, log, ls } = mapStorage();
  let reloads = 0, note = null;
  const FileReader = function () { this.readAsText = () => { this.result = copyText; this.onload(); }; };
  const body = [S.engine, S.ls, S.stdKey || "", "const playerName = \"fox-1234\";", S.plan || "", S.load].join("\n") + "\n;return loadLocalSave;";
  const fn = new Function("localStorage", "location", "FileReader", "saveNote", "loadEconomyState", "loadFormState", "loadDiscoveryState", body)(
    ls, { reload: () => { reloads += 1; } }, FileReader, (m) => { note = m; },
    (e) => { if (opts.ecoThrows) throw new Error("bad purse"); return { purse: e }; },
    (f) => (f ? { form: f } : null),
    (d) => ({ entries: d && d.entries ? d.entries : {} }));
  fn({});
  return { entries: [...store.entries()], log, reloads, note };
}

// The tree's own saveFileContents, fed a fixed record.
function runSave(S) {
  const body = [S.save].join("\n") + "\n;return saveFileContents;";
  const fn = new Function("playerName", "standings", "outbox", "outboxFolded", "outboxDropped", "BACKEND", "eco", "ecoOutbox", "formState", "ideaOutbox", "snapshotIndex", "discoveryState", body)(
    "fox-4242", { best: 1234, daily: { "2026-12-15": { claimed: true, score: 1234 } } }, ["MARK|a", "MARK|b"], ["F|1"], 3, { lastPostedScore: 777 },
    { ledger: [1, 2] }, ["E|1"], "form-phext", ["IDEA|1"], ["SNAP|x"], { entries: { "door|witnessed": 4875 } });
  return fn();
}

export async function extract2Pins(treeUrl, refUrl) {
  const out = [];
  const pin = (name, ok, extra = "") => out.push([name, !!ok, String(extra)]);
  const S = sources(treeUrl);
  const R = refUrl && existsSync(new URL("game3.js", refUrl)) ? sources(refUrl) : null;
  let E = null;
  try { E = S.engine ? new Function(S.engine + "\n;return { persistStore, persistStandings, persistWipe, persistRestore };")() : null; } catch (e) { E = null; }

  // 1. the engine's store: LS semantics, executed.
  let storeOk = false, storeNote = S.engine ? "" : "no PERSIST-ENGINE block in persistence.js";
  if (E) {
    try {
      const a = mapStorage(), st = E.persistStore(() => a.ls);
      st.set("k", { x: [1, "two"] });
      const rt = JSON.stringify(st.get("k", null)) === JSON.stringify({ x: [1, "two"] }) && a.store.get("k") === "{\"x\":[1,\"two\"]}";
      const dflt = st.get("missing", 7) === 7;
      a.store.set("bad", "{not json"); const garbage = st.get("bad", "d") === "d";
      a.store.set("nul", "null"); const nul = st.get("nul", "d") === null; // a stored null is a value, not "missing"
      const t = mapStorage({ throwGet: true, throwSet: true }), st2 = E.persistStore(() => t.ls);
      let threw = false; try { st2.set("k", 1); } catch (e) { threw = true; }
      const absent = E.persistStore(() => { throw new ReferenceError("localStorage is not defined"); });
      let threw2 = false; try { absent.set("k", 1); } catch (e) { threw2 = true; }
      storeOk = rt && dflt && garbage && nul && st2.get("k", "d") === "d" && !threw && absent.get("k", 5) === 5 && !threw2;
      storeNote = `rt=${rt} dflt=${dflt} garbage=${garbage} nul=${nul} throwSafe=${!threw && !threw2}`;
    } catch (e) { storeNote = String(e && e.message || e); }
  }
  pin("PIN-EX2-1: persistence.js holds the store (persistStore) — JSON round-trip, the default on a missing key or unparseable value, a stored null kept as null, and a throwing or absent storage reads the default and drops the write without throwing (game3.js's LS semantics, now the engine's)", storeOk, storeNote);

  // 2. the engine's race seam, executed.
  let raceOk = false, raceNote = S.engine ? "" : "no engine";
  if (E) {
    try {
      const a = mapStorage();
      a.store.set("std", JSON.stringify({ best: 999, daily: { d: 1 } }));
      const st = E.persistStore(() => a.ls), sd = E.persistStandings(st, "std", { best: 0, daily: {} });
      const booted = sd.record.best === 999;
      const armedWrite = sd.update((r) => { r.best = 1500; }) === true && JSON.parse(a.store.get("std")).best === 1500;
      sd.disarm((r) => { r.best = 0; r.daily = {}; });
      E.persistWipe(() => a.ls, ["std"]);
      const zeroed = sd.disarmed === true && sd.record.best === 0 && Object.keys(sd.record.daily).length === 0;
      const u = sd.update((r) => { r.best = 2000; }), w = sd.write();
      const closed = u === false && w === false && !a.store.has("std") && sd.record.best === 0;
      const b = mapStorage(); b.store.set("a", "1"); b.store.set("b", "2"); b.store.set("c", "3");
      E.persistWipe(() => b.ls, ["a", "b", "c"].map((k) => k)); const wipeAll = b.store.size === 0;
      const c = mapStorage({ throwRemove: ["b"] }); c.store.set("a", "1"); c.store.set("b", "2"); c.store.set("c", "3");
      E.persistWipe(() => c.ls, ["a", "b", "c"]); const wipeOn = !c.store.has("a") && c.store.has("b") && !c.store.has("c");
      const fresh = E.persistStandings(E.persistStore(() => mapStorage().ls), "std", { best: 0, daily: {} });
      raceOk = booted && armedWrite && zeroed && closed && wipeAll && wipeOn && fresh.record.best === 0;
      raceNote = `booted=${booted} armedWrite=${armedWrite} zeroed=${zeroed} closed=${closed} wipeAll=${wipeAll} wipeOn=${wipeOn}`;
    } catch (e) { raceNote = String(e && e.message || e); }
  }
  pin("PIN-EX2-2: the standings race seam is the engine's (persistStandings + persistWipe) — an armed record writes through; disarm() zeroes it through the game's zeroing; after the wipe neither update() nor write() resurrects the key (the EE 4259 b415 race, closed in the engine); a refused removal never stops the rest of the wipe", raceOk, raceNote);

  // 3. the game's glue routes through the engine — and runs.
  const g = S.g;
  const routed = !!S.engine && !!S.ls && S.ls.includes("persistStore(() => localStorage)") &&
    g.includes("const standingsStore = persistStandings(LS, STANDINGS_KEY, { best: 0, daily: {} });") && g.includes("const standings = standingsStore.record;") &&
    g.includes("standingsStore.update((rec) => {") && g.includes("standingsStore.disarm((rec) => { rec.best = 0; rec.daily = {}; });") &&
    g.includes("persistWipe(() => localStorage, NEW_GAME_KEYS);") && g.includes("standingsStore.write();") &&
    g.includes("persistRestore(LS, data, SAVE_RESTORE_PLAN);") && !/\blet startingOver\b/.test(g) &&
    !/localStorage\.(getItem|setItem|removeItem)\(/.test(g.slice(g.indexOf("// ---------- persistence helpers"), g.indexOf("// ---------- persistence helpers") + 400)) &&
    !g.includes('LS.set("nova-phox-standings", standings);');
  pin("PIN-EX2-3: game3.js's persistence glue routes through the one boundary — LS is persistStore(() => localStorage); the standings record is standingsStore.record (persistStandings, key STANDINGS_KEY); recordStandings writes by update(), saveGameNow by the guarded write(), startNewGame disarms then persistWipe()s NEW_GAME_KEYS; loadLocalSave restores by persistRestore(SAVE_RESTORE_PLAN); no startingOver flag or raw standings write is left in the glue", routed);

  // 4. save-load parity with the pre-extraction tree, executed.
  let parity = false, parityNote = "";
  try {
    if (!S.plan) throw new Error("no SAVE_RESTORE_PLAN");
    if (!R) throw new Error("no reference tree");
    const copy = runSave(S);
    const v2 = JSON.stringify({ kind: "nova-phox-save", version: 2, name: "", standings: { best: 5, daily: {} }, outbox: ["M"], dropped: "x" }); // no posted, no folded, no purse, no form: every default row runs
    const cases = [["v3 round-trip", copy, {}], ["v2 copy (no purse, no form)", v2, {}], ["purse throws mid-restore", copy, { ecoThrows: true }],
      ["not a save", JSON.stringify({ kind: "other" }), {}], ["unparseable", "{oops", {}]];
    const bad = [];
    for (const [name, text, o] of cases) {
      const a = runLoad(S, text, o), b = runLoad(R, text, o);
      if (JSON.stringify(a) !== JSON.stringify(b)) bad.push(name);
    }
    const rt = runLoad(S, copy, {});
    const got = Object.fromEntries(rt.entries.map(([k, v]) => [k, JSON.parse(v)]));
    const want = JSON.parse(copy);
    const roundTrip = rt.reloads === 1 && rt.entries.length === 12 && got["nova-phox-name"] === want.name &&
      JSON.stringify(got["nova-phox-standings"]) === JSON.stringify(want.standings) && JSON.stringify(got["nova-phox-outbox"]) === JSON.stringify(want.outbox) &&
      got["nova-phox-posted"] === 777 && JSON.stringify(got["nova-phox-snapshots"]) === JSON.stringify(want.snapshots);
    parity = bad.length === 0 && roundTrip;
    parityNote = `mismatch=[${bad.join("; ")}] roundTrip=${roundTrip} keys=${rt.entries.length}`;
  } catch (e) { parityNote = String(e && e.message || e); }
  pin("PIN-EX2-4 (behaviour-preserving): a save loads back exactly as it did — the tree's own saveFileContents -> loadLocalSave round trip restores all 12 keys and reloads once; and for a v3 copy, a v2 copy, a purse that throws mid-restore, a non-save and an unparseable file, the tree's persistRestore(SAVE_RESTORE_PLAN) path leaves the identical store, in the identical write order, with the same reloads and note, as demo368's straight-line loadLocalSave", parity, parityNote);

  // G. guard (both trees): the tree's own LS and a v3 copy's load.
  let guard = false, guardNote = "";
  try {
    const a = mapStorage();
    const LS = new Function("localStorage", [S.engine, S.ls].join("\n") + "\n;return LS;")(a.ls);
    LS.set("k", [1, 2]); const ok1 = JSON.stringify(LS.get("k", null)) === "[1,2]" && LS.get("none", "d") === "d";
    const copy = runSave(S), r = runLoad(S, copy, {}), n = runLoad(S, JSON.stringify({ kind: "x" }), {});
    guard = ok1 && r.reloads === 1 && r.entries.length === 12 && n.reloads === 0 && n.entries.length === 0 && /not a Nova Phox save copy/.test(n.note || "");
    guardNote = `ls=${ok1} loaded=${r.entries.length} reloads=${r.reloads} refused=${n.entries.length === 0}`;
  } catch (e) { guardNote = String(e && e.message || e); }
  pin("PIN-EX2-G (GUARD): on any tree the store round-trips and defaults, a v3 save copy loads all 12 keys and reloads once, and a non-save is refused with nothing written", guard, guardNote);
  return out;
}
