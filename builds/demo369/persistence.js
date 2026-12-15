// ---------- persistence (demo181): snapshot trigger index + discovery state --
// Penny persistence proposals 1 + 3 (APPROVED EE 1838; DESIGN EE 1839-1840).
// Proposal 1: an append-only index of snapshot moments — one SNAP line per
// v1 trigger event (realm crossing, death, quest completion, rung purchase,
// bench use). Proposal 3: a discovery record — the interactions a player
// has witnessed or bench-tested, with the EE each was first seen.
//
// This module is pure logic: no DOM, no storage, no clock of its own —
// exactly like ideas.js / identity.js. The EE is passed in by the glue
// (game3.js, via currentEE(Date.now()) from identity.js). The game glue
// owns persistence (localStorage) and the network (the shared-chart
// outbox); tests drive this file directly.

// ---------- caps -------------------------------------------------------------
// The local snapshot index is capped: when a new entry would pass the
// cap, the OLDEST entries are dropped (dropped-oldest) so the newest
// SNAPSHOT_INDEX_CAP entries are always kept. This is stated behaviour,
// never silent corruption: the shared-chart SNAP lines already queued
// through the outbox are unaffected — the cap bounds only the local index.
export const SNAPSHOT_INDEX_CAP = 200;

// The v1 trigger set (DESIGN EE 1839-1840): bounded, named choke points
// only — NOT every beat.
export const SNAP_TRIGGERS = ["cross", "death", "quest", "rung", "bench"];

// ---------- base64 (for the chart lines; no dependencies) --------------------
// Player names ride base64-UTF-8 (the ideas.js chart-line pattern), so a
// name can hold pipes, spaces, and any alphabet without breaking the
// line format. Names are kept distinct from other modules' helpers:
// build3.py inlines every module into one scope.
const PERSIST_B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
const _persistEnc = new TextEncoder();
export function persistB64Encode(text) {
  const bytes = _persistEnc.encode(String(text));
  let out = "";
  for (let i = 0; i < bytes.length; i += 3) {
    const a = bytes[i], b = bytes[i + 1] || 0, c = bytes[i + 2] || 0;
    out += PERSIST_B64[a >> 2] + PERSIST_B64[((a & 3) << 4) | (b >> 4)];
    out += i + 1 < bytes.length ? PERSIST_B64[((b & 15) << 2) | (c >> 6)] : "=";
    out += i + 2 < bytes.length ? PERSIST_B64[c & 63] : "=";
  }
  return out;
}
export function persistB64Decode(b64) {
  const clean = String(b64).replace(/[^A-Za-z0-9+/=]/g, "");
  const bytes = [];
  for (let i = 0; i < clean.length; i += 4) {
    const a = PERSIST_B64.indexOf(clean[i]), b = PERSIST_B64.indexOf(clean[i + 1]);
    const c = PERSIST_B64.indexOf(clean[i + 2]), d = PERSIST_B64.indexOf(clean[i + 3]);
    if (a < 0 || b < 0) break;
    bytes.push((a << 2) | (b >> 4));
    if (c >= 0) bytes.push(((b & 15) << 4) | (c >> 2));
    if (d >= 0 && c >= 0) bytes.push(((c & 3) << 6) | d);
  }
  return new TextDecoder().decode(new Uint8Array(bytes));
}

// ---------- SNAP lines ---------------------------------------------------------
// Format (DESIGN EE 1839-1840, one append-only line kind):
//   SNAP|v1|<trigger>|<EE>|<player name b64>|<player number or ->|<realm>|<x,y,z>
// The index is a log, not a state: no latest-wins resolution; readers
// parse in order. Position follows the game3.js console-readout
// precedent (one decimal place per axis).
function _snapPos(e) {
  if (e && e.pos) return [Number(e.pos.x) || 0, Number(e.pos.y) || 0, Number(e.pos.z) || 0];
  return [Number(e && e.x) || 0, Number(e && e.y) || 0, Number(e && e.z) || 0];
}
const _fmtCoord = (n) => (Math.round(Number(n) * 10) / 10).toFixed(1);
export function snapLine(entry) {
  const [x, y, z] = _snapPos(entry);
  const num = entry.playerNumber === null || entry.playerNumber === undefined || entry.playerNumber === ""
    ? "-" : String(entry.playerNumber);
  return ["SNAP", "v1", String(entry.trigger), String(Math.max(1, Math.floor(Number(entry.ee) || 1))),
    persistB64Encode(entry.playerName || ""), num, String(entry.realm || ""),
    `${_fmtCoord(x)},${_fmtCoord(y)},${_fmtCoord(z)}`].join("|");
}
export const serializeSnapshot = snapLine;
export function parseSnapLine(line) {
  if (typeof line !== "string") return null;
  const p = line.trim().split("|");
  if (p.length !== 8 || p[0] !== "SNAP" || p[1] !== "v1") return null;
  const ee = Number(p[3]);
  const xyz = p[7].split(",").map(Number);
  if (!Number.isFinite(ee) || xyz.length !== 3 || xyz.some((n) => !Number.isFinite(n))) return null;
  return { trigger: p[2], ee, playerName: persistB64Decode(p[4]),
    playerNumber: p[5] === "-" ? null : p[5], realm: p[6],
    x: xyz[0], y: xyz[1], z: xyz[2] };
}
export function parseSnapScroll(text) {
  const out = [];
  for (const line of String(text || "").split("\n")) {
    const e = parseSnapLine(line);
    if (e) out.push(e);
  }
  return out;
}
// Append one entry to a local index array, enforcing the cap with
// dropped-oldest behaviour (see the cap note above). Pure: returns a
// new array; the input is not mutated.
export function pushSnapshot(index, entry) {
  const next = [...(Array.isArray(index) ? index : []), entry];
  return next.length > SNAPSHOT_INDEX_CAP ? next.slice(next.length - SNAPSHOT_INDEX_CAP) : next;
}

// ---------- discovery state (Proposal 3) ---------------------------------------
// A persisted set of interactions the player has witnessed or
// bench-tested. Entries are keyed `<interaction id>|<witnessed|bench>`
// with the first-seen EE: witnessed and bench are DISTINCT entries for
// the same interaction, and noting an entry that already exists is a
// no-op (deduped — the first-seen EE stands). State shape is plain
// JSON data ({ entries: { "<id>|<mode>": <EE> } }) so the glue can
// persist it with the LS helper exactly like the introduced set.
export const DISCOVERY_MODES = ["witnessed", "bench"];
export function discoveryKey(interactionId, mode) { return `${interactionId}|${mode}`; }
export function newDiscoveryState() { return { entries: {} }; }
export function loadDiscoveryState(raw) {
  const st = newDiscoveryState();
  if (!raw) return st;
  if (typeof raw === "string") return parseDiscovery(raw);
  const entries = raw.entries && typeof raw.entries === "object" ? raw.entries : raw;
  if (entries && typeof entries === "object") {
    for (const [k, v] of Object.entries(entries)) {
      const i = k.lastIndexOf("|");
      if (i <= 0) continue;
      const mode = k.slice(i + 1);
      if (!DISCOVERY_MODES.includes(mode)) continue;
      const ee = Number(v);
      if (Number.isFinite(ee) && ee >= 1) st.entries[k] = Math.floor(ee);
    }
  }
  return st;
}
export function noteDiscovery(state, interactionId, mode, ee) {
  if (!state || typeof state !== "object") state = newDiscoveryState();
  if (!state.entries || typeof state.entries !== "object") state.entries = {};
  if (!DISCOVERY_MODES.includes(mode)) return state;
  const key = discoveryKey(String(interactionId), mode);
  if (!(key in state.entries)) state.entries[key] = Math.max(1, Math.floor(Number(ee) || 1));
  return state;
}
export const discoveryNote = noteDiscovery;
export function hasDiscovery(state, interactionId, mode) {
  return !!(state && state.entries && discoveryKey(String(interactionId), mode) in state.entries);
}
export const discoveryHas = hasDiscovery;
// Serialize as DISC lines, one per entry, in first-seen order of the
// entries object: DISC|v1|<interaction id>|<witnessed|bench>|<EE>
export function serializeDiscovery(state) {
  const entries = (state && state.entries) || {};
  return Object.entries(entries).map(([k, ee]) => {
    const i = k.lastIndexOf("|");
    return ["DISC", "v1", k.slice(0, i), k.slice(i + 1), String(ee)].join("|");
  }).join("\n");
}
export function parseDiscovery(text) {
  const st = newDiscoveryState();
  for (const line of String(text || "").split("\n")) {
    const p = line.trim().split("|");
    if (p.length !== 5 || p[0] !== "DISC" || p[1] !== "v1") continue;
    noteDiscovery(st, p[2], p[3], Number(p[4]));
  }
  return st;
}

// PERSIST-ENGINE-BEGIN (EXTRACT-2, EE 4875) -----------------------------------
// The persistence MACHINERY, behind this module's boundary (E7 Persistence,
// engine extraction step 2). The game supplies only its facts as
// parameters: which keys, what a save copy restores, what a fresh standings
// record looks like and how a score is recorded. Behaviour-preserving: each
// piece is the glue that stood in game3.js, lifted verbatim in effect.
//
// persistStore(storage): the JSON key/value store (game3.js's LS). The
// storage is a getter, read inside the try exactly as the glue read the
// global localStorage — so a throwing or absent storage (private mode, a
// sandboxed frame) still reads the default and drops the write.
export function persistStore(storage) {
  return {
    get(k, d) {
      try {
        const v = storage().getItem(k);
        return v === null ? d : JSON.parse(v);
      } catch (e) { return d; }
    },
    set(k, v) {
      try { storage().setItem(k, JSON.stringify(v)); } catch (e) { /* private mode */ }
    },
  };
}

// persistStandings(store, key, fresh): the race-safe standings record (the
// EE 4259 fix, PIN-SR). `record` is the one in-memory object the game reads
// (loaded once, at boot). Every writer goes through update()/write(), and
// both are no-ops once disarm() has run: a start-over disarms the record
// BEFORE its wipe, so no writer firing in the removeItem -> unload window
// (the 5 s interval, syncHud, a late save) can resurrect the wiped key with
// the old record. disarm(zero) also zeroes the in-memory record, through
// the game's own zeroing (the schema is the game's).
export function persistStandings(store, key, fresh) {
  const record = store.get(key, fresh);
  let disarmed = false;
  return {
    record,
    key,
    get disarmed() { return disarmed; },
    update(apply) {
      if (disarmed) return false;
      apply(record);
      store.set(key, record);
      return true;
    },
    write() {
      if (disarmed) return false;
      store.set(key, record);
      return true;
    },
    disarm(zero) {
      disarmed = true;
      if (typeof zero === "function") zero(record);
    },
  };
}

// persistWipe(storage, keys): remove each key, each in its own try (one
// refused removal never stops the rest) — the start-over's wipe.
export function persistWipe(storage, keys) {
  for (const k of keys) {
    try { storage().removeItem(k); } catch (e) { /* private mode */ }
  }
}

// persistRestore(store, data, plan): write a save copy back, key by key, in
// the plan's order. Each plan row is [key, value(data)] or
// [key, value(data), when(data)]; a row whose when() is false is not
// written. A value() that throws stops the restore where it stands (rows
// before it are written) and the throw reaches the caller — as the glue's
// straight-line LS.set calls did.
export function persistRestore(store, data, plan) {
  let written = 0;
  for (const row of plan) {
    const [key, value, when] = row;
    if (typeof when === "function" && !when(data)) continue;
    store.set(key, value(data));
    written += 1;
  }
  return written;
}
// PERSIST-ENGINE-END
