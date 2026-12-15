// ---------- quest givers (EE 1576, F-GAME-84 slice S1) -------------------
// The shared quest-giver system: characters who stand in the world
// and offer a task, in the game's existing UI terms only (design
// QUEST-GIVERS-DESIGN.md section 2 + build plan section 6). This
// module is pure logic: no DOM, no storage, no clock, no network —
// exactly like collectibles.js / economy.js. The game glue
// (game3.js) owns persistence, the meshes, the beats, and the HUD;
// tests drive this file directly.
//
// One active giver-quest at a time. Progress is a per-quest value
// beside the existing counters: for a meeting quest it is the
// DELTA of the Homecoming grants count from the moment the quest
// was accepted — meetings before the quest started never count,
// and a returning friend never recounts (the grants set only
// grows on a first meeting; see collectibles.js applyCollectAnswer).
// Completion itself is never held here alone: the glue inscribes
// it via sub.log under QG_OP (world.js SCORE_WEIGHTS).

export const QG_LS_KEY = "nova-phox-quest-givers";
export const QG_OP = "giver"; // the ONE inscription op for ALL givers (S1 decision)
// The giver range: the same reach as a Homecoming meeting
// (collectibles.js COLLECT_MEET_RANGE = 3.2) — one character
// interaction distance for the whole game.
export const QG_MEET_RANGE = 3.2;

// ROSTER-LOAD-BEGIN (EXTRACT-4B, EE 4880): the roster is DATA in
// roster.json — the 11 quest givers (their records), their scripts'
// data tables (the static offer/complete lines, the voice order and
// texture) and the named places — read through this ONE seam (the
// EXTRACT-1 sense-vocab / EXTRACT-3 tuning idiom). Node loads the file
// as a JSON module; build3.py bakes the same file in place of the
// import line. Behaviour-preserving: every record, line and voice
// entry is exactly the value its literal held (PIN-EX4B-1 proves it
// against the pristine literals). The per-field provenance comments
// that stood beside the literals moved into roster.json's "notes",
// which is documentation only: no note ever becomes a property.
//
// The registry, as it was: names and role lines are verbatim from
// QUEST-GIVERS-CAST.md (Emi Prime's cast, EE 1575) — never altered.
// Placement is a build detail under the design's rule: the giver
// stands the way Homecoming characters stand, in the named realm,
// reachable on foot from its Arrival, clear of the Arrival pad
// (the Homecoming clearing rule: Chebyshev distance from (8,8) > 7).
// Counts are tuning values, marked as tuning in the design (6.2).
import NF_ROSTER_DATA from "./roster.json" with { type: "json" };
// The loader fails closed: a malformed roster throws at load rather than
// shipping a half-cast world. Checked: every giver has a unique id and
// its string fields; a placed giver has a realm and integer cell; a
// static line pair exists exactly for the givers whose lines are not
// composed (counter "ordered-meet" composes, qgComposedBeatText); the
// voice order names every giver once and each has a texture; every
// place a places-quest names is a known place.
export function rosterLoad(data) {
  const fail = (why) => { throw new Error("roster.json: " + why); };
  if (!data || typeof data !== "object") fail("no roster");
  const givers = data.givers, lines = data.lines || {}, voice = data.voice, places = data.places;
  if (!Array.isArray(givers) || !givers.length) fail("no givers");
  if (!Array.isArray(places)) fail("no places");
  if (!voice || !Array.isArray(voice.order) || !voice.texture || typeof voice.texture !== "object") fail("no voice table");
  const placeIds = new Set(places.map((pl) => pl && pl.id));
  const ids = new Set();
  const beatLines = {};
  for (const g of givers) {
    if (!g || typeof g.id !== "string" || !g.id) fail("a giver has no id");
    if (ids.has(g.id)) fail("giver " + g.id + " is listed twice");
    ids.add(g.id);
    for (const f of ["name", "role", "counter", "offerBeat", "completeBeat", "completeDetail"]) {
      if (typeof g[f] !== "string" || !g[f]) fail("giver " + g.id + " has no " + f);
    }
    if (g.realm !== undefined && !(typeof g.realm === "string" && Number.isInteger(g.bx) && Number.isInteger(g.bz))) fail("giver " + g.id + " is placed without a realm cell");
    if (g.realm === undefined && g.form !== "companion") fail("giver " + g.id + " has neither a placement nor a companion form");
    if (Array.isArray(g.places) && g.places.some((id) => !placeIds.has(id))) fail("giver " + g.id + " names an unknown place");
    const composed = g.counter === "ordered-meet";
    const ln = lines[g.id];
    if (composed && ln) fail("giver " + g.id + " composes its lines; a static copy would drift");
    if (!composed) {
      if (!ln || typeof ln.offer !== "string" || typeof ln.complete !== "string") fail("giver " + g.id + " has no offer/complete lines");
      beatLines[g.offerBeat] = ln.offer;
      beatLines[g.completeBeat] = ln.complete;
    }
    if (typeof voice.texture[g.id] !== "string") fail("giver " + g.id + " has no voice texture");
  }
  for (const id of Object.keys(lines)) if (!ids.has(id)) fail("lines for an unknown giver " + id);
  if (voice.order.length !== ids.size || voice.order.some((id) => !ids.has(id)) || new Set(voice.order).size !== ids.size) fail("the voice order does not name every giver once");
  return { givers, places, beatLines, order: voice.order, texture: voice.texture };
}
const NF_ROSTER = rosterLoad(NF_ROSTER_DATA);
export const QUEST_GIVERS = NF_ROSTER.givers;
// The givers' static script lines (BEAT id -> text), in roster order:
// game3.js BEAT_LINES spreads these in place of its former literals.
export const QG_ROSTER_BEAT_LINES = NF_ROSTER.beatLines;
// The giver voice tables (game3.js Q3: the register order and texture).
export const QG_ROSTER_VOICE_ORDER = NF_ROSTER.order;
export const QG_ROSTER_VOICE_TEXTURE = NF_ROSTER.texture;

// The named places a places-quest can name (S2, gap G2: NO place-
// discovery system exists \u2014 these ids are the detector composite's
// vocabulary, nothing more). Detectors (game3.js glue): the Hall =
// playerInHall()/inTheHall(); the telling door = tellingDoorAimed()
// in-session; The Workshop = realm entry (qgPlaceForRealm below).
export const QG_PLACES = NF_ROSTER.places; // EXTRACT-4B: roster.json places
// ROSTER-LOAD-END
export function qgPlaceById(id) {
  return QG_PLACES.find((p) => p.id === id) || null;
}
// Which named place, if any, ENTERING a realm visits: only The
// Workshop is a realm. Every other realm entry visits no named
// place (the wrong-realm negative, pinned).
export function qgPlaceForRealm(realmId) {
  return realmId === "workshop" ? "workshop" : null;
}

export function giverById(id) {
  return QUEST_GIVERS.find((g) => g.id === id) || null;
}

// ---------- the per-quest record (one LS record, game3.js persists it) ---
export function newQuestGiverState() {
  return { active: null, progress: 0, baseline: 0, offered: [], completed: [], places: [], matBaseline: {}, matGains: {}, orderedMet: [], orderedSpent: false, realmBaseline: [], realmCounted: [] };
}

// Sanitise a materials record ({ BLOCK id -> count }): numeric keys,
// counts clamped to non-negative integers; anything else drops.
function qgCleanMatRecord(raw) {
  const out = {};
  if (!raw || typeof raw !== "object") return out;
  for (const k of Object.keys(raw)) {
    const b = Number(k);
    if (!Number.isInteger(b) || b < 0) continue;
    if (Number.isFinite(raw[k])) out[b] = Math.max(0, Math.floor(raw[k]));
  }
  return out;
}

// Defensive load, in the shipped sanitising idiom (loadEconomyState):
// unknown giver ids drop, counts clamp to non-negative integers.
export function loadQuestGiverState(raw) {
  const st = newQuestGiverState();
  if (!raw || typeof raw !== "object") return st;
  if (typeof raw.active === "string" && giverById(raw.active)) st.active = raw.active;
  if (Number.isFinite(raw.progress)) st.progress = Math.max(0, Math.floor(raw.progress));
  if (Number.isFinite(raw.baseline)) st.baseline = Math.max(0, Math.floor(raw.baseline));
  for (const k of ["offered", "completed"]) {
    if (Array.isArray(raw[k])) {
      st[k] = [...new Set(raw[k].filter((id) => typeof id === "string" && giverById(id)))];
    }
  }
  if (Array.isArray(raw.places)) {
    st.places = [...new Set(raw.places.filter((id) => typeof id === "string" && qgPlaceById(id)))];
  }
  st.matBaseline = qgCleanMatRecord(raw.matBaseline);
  st.matGains = qgCleanMatRecord(raw.matGains);
  if (Array.isArray(raw.orderedMet)) {
    st.orderedMet = [...new Set(raw.orderedMet.filter((id) => typeof id === "string"))];
  }
  st.orderedSpent = raw.orderedSpent === true;
  // S10 (EE 1596): Claude's realm sets \u2014 the accept-time
  // visitedLife snapshot and the realms counted since. Plain realm
  // id strings, deduped; anything else drops.
  for (const k of ["realmBaseline", "realmCounted"]) {
    if (Array.isArray(raw[k])) {
      st[k] = [...new Set(raw[k].filter((id) => typeof id === "string" && id))];
    }
  }
  // A places quest's progress IS its visited set's size \u2014 keep the
  // two in step across a load, whatever the record carried.
  const ag = st.active ? giverById(st.active) : null;
  if (ag && ag.counter === "places") st.progress = st.places.length;
  // A realms quest's progress IS its counted set's size \u2014 keep the
  // two in step across a load, whatever the record carried.
  if (ag && ag.counter === "realms") st.progress = st.realmCounted.length;
  // An ordered-meet record keeps only the valid PREFIX of its
  // giver's sequence ([], [A], or [A, B]) \u2014 anything past the
  // first out-of-order id drops, and progress mirrors the kept
  // length. A record holding the full sequence in order was never
  // spent, whatever its spent flag claims.
  if (ag && ag.counter === "ordered-meet") {
    const want = [ag.meetA.id, ag.meetB.id];
    const kept = [];
    for (const id of st.orderedMet) { if (id === want[kept.length]) kept.push(id); else break; }
    st.orderedMet = kept;
    st.progress = kept.length;
    if (kept.length >= 2) st.orderedSpent = false;
  }
  if (!st.active) { st.progress = 0; st.baseline = 0; st.places = []; st.matBaseline = {}; st.matGains = {}; st.orderedMet = []; st.orderedSpent = false; st.realmBaseline = []; st.realmCounted = []; }
  return st;
}

// ---------- counters -------------------------------------------------------
// The Homecoming met count, read from the grants set the shipped
// game already keeps (collectBoardLine counts the same keys).
export function qgGrantsCount(grants) {
  return grants && typeof grants === "object" ? Object.keys(grants).length : 0;
}

// Progress is the grants DELTA from quest start: the baseline is
// captured at accept time, so nothing met before counts, and the
// set shape means an already-met friend can never recount.
export function qgProgressFor(state, grantsCount) {
  if (!state || !state.active) return 0;
  return Math.max(0, (Number(grantsCount) || 0) - (state.baseline || 0));
}

// Fold the current grants count into the record; returns true when
// the progress value moved (the glue persists + repaints on a move).
export function qgSyncProgress(state, grantsCount) {
  // The grants delta drives MEETINGS quests only; a places quest's
  // progress is its visited set (qgVisitPlace), a realms quest's is
  // its counted set (qgRecordRealmVisit), and neither moves here.
  const g = state && state.active ? giverById(state.active) : null;
  if (g && g.counter !== "meetings") return false;
  const p = qgProgressFor(state, grantsCount);
  if (p === state.progress) return false;
  state.progress = p;
  return true;
}

// ---------- proximity: nearest giver + the approach edge -------------------
// The nearest standing giver inside the meet range, or null —
// nearestMeeting's shape, over the giver registry's placements.
export function qgNearestGiver(givers, realmId, x, z, range) {
  const r = Number.isFinite(range) ? range : QG_MEET_RANGE;
  let best = null, bestD = Infinity;
  for (const g of givers || []) {
    if (g.realm !== realmId) continue;
    const d = Math.hypot(g.bx + 0.5 - x, g.bz + 0.5 - z);
    if (d < bestD) { bestD = d; best = g; }
  }
  return best && bestD <= r ? { giver: best, dist: bestD } : null;
}

// Edge trigger, collectNearId's discipline: standing inside a
// giver's range fires once per approach, never per frame; leaving
// the range re-arms the edge.
export function qgEdgeStep(prevNearId, nearId) {
  const near = nearId || null;
  return { nearId: near, fired: near && near !== prevNearId ? near : null };
}

// ---------- the loop: offer / accept / complete ----------------------------
// What an approach edge does, decided purely:
//   another quest active  -> "busy"   (this giver's offer waits)
//   this quest, target met -> "complete"
//   this quest, in flight  -> "none"  (no re-offer while it runs)
//   no quest active        -> "offer" (the quest accepts on approach)
export function qgApproach(state, giverId) {
  if (!state) return { action: "none" };
  if (state.active && state.active !== giverId) return { action: "busy", active: state.active };
  const giver = giverById(giverId);
  if (!giver) return { action: "none" };
  if (state.active === giverId) {
    return qgQuestReady(state, giver) ? { action: "complete" } : { action: "none" };
  }
  return { action: "offer" };
}

// Accept on the approach interaction itself (no new dialog UI):
// the baseline is the grants count NOW, so the quest counts only
// meetings that happen while it is active.
export function qgAccept(state, giverId, grantsCount, materialsCounts, visitedRealms) {
  if (!state || state.active || !giverById(giverId)) return false;
  state.active = giverId;
  state.baseline = Number(grantsCount) || 0;
  state.progress = 0;
  // S5 (EE 1584): the materials snapshot at accept \u2014 the pack's
  // counts NOW, keyed by BLOCK id. Gains are counted from here by
  // qgRecordMaterial at the chisel-yield seam; the snapshot is the
  // record that holdings at accept never count as gains.
  state.matBaseline = qgCleanMatRecord(materialsCounts);
  state.matGains = {};
  state.orderedMet = []; // S6: no meeting before the quest counts
  state.orderedSpent = false;
  state.places = []; // snapshot semantics: nothing visited before counts
  // S10 (EE 1596): the realms snapshot \u2014 visitedLife AS IT STANDS
  // at accept, copied into the record. A realm in the snapshot was
  // visited before the quest and never counts for it; the snapshot
  // is taken once, here, and never refreshed (not even by a death:
  // beginLife() resets visitedLife, never this record).
  state.realmBaseline = [...new Set((Array.isArray(visitedRealms) ? visitedRealms : []).filter((id) => typeof id === "string" && id))];
  state.realmCounted = [];
  if (!state.offered.includes(giverId)) state.offered.push(giverId);
  return true;
}

// Complete on return to the giver with the target met. The record
// clears back to its free state; the completed set persists. A
// giver whose quest was completed can offer again (qgApproach
// sees no active quest), but firstTime is true only once — the
// glue inscribes only on firstTime, so a repeat completion never
// re-inscribes or re-scores.
export function qgComplete(state, giverId) {
  const giver = giverById(giverId);
  if (!state || !giver || state.active !== giverId) return { done: false, firstTime: false };
  if (!qgQuestReady(state, giver)) return { done: false, firstTime: false };
  const firstTime = !state.completed.includes(giverId);
  if (firstTime) state.completed.push(giverId);
  state.active = null;
  state.progress = 0;
  state.baseline = 0;
  state.places = [];
  state.matBaseline = {};
  state.matGains = {};
  state.orderedMet = [];
  state.orderedSpent = false;
  state.realmBaseline = [];
  state.realmCounted = [];
  return { done: true, firstTime };
}

// ---------- places progress (S2: The Bard) ---------------------------------
// Record one detector sighting. Counts ONLY while a places quest
// naming that place is active, each place exactly once, in any
// order; visits before the quest starts never count (qgAccept
// clears the set \u2014 the places form of S1's delta-from-start rule).
// Returns true when progress moved (the glue persists + repaints).
export function qgVisitPlace(state, placeId) {
  if (!state || !state.active) return false;
  const giver = giverById(state.active);
  if (!giver || giver.counter !== "places") return false;
  if (!Array.isArray(giver.places) || !giver.places.includes(placeId)) return false;
  if (!Array.isArray(state.places)) state.places = [];
  if (state.places.includes(placeId)) return false;
  state.places.push(placeId);
  state.progress = state.places.length;
  return true;
}

// ---------- realms progress (S10: Claude) ----------------------------------
// Record one realm ENTRY event. The glue calls this ONLY from
// identityEnterRealm() \u2014 the entry seam every arrival path rides
// (crossings, the dial, spawn), the same seam S2 hooked for the
// Bard's Workshop place tick. Progress is entry EVENTS judged
// against the per-quest record, never a portal counter (none
// exists, gap G5) and never a diff of visitedLife itself.
// Semantics, pinned (EE 1596):
//   - counts ONLY while a realms quest is active: entries before
//     the quest starts, and entries under another giver's quest,
//     count nothing;
//   - entering the giver's own home realm never counts \u2014 for
//     Claude that is Nova Prime ("nova", his registry realm):
//     the quest's word is realms BEYOND Nova Prime;
//   - The Workshop never counts: noteVisited() excludes it from
//     visitedLife (identity.js) and this quest rides visitedLife,
//     so its exclusion is pinned here too, never changed;
//   - a realm already in the accept-time snapshot
//     (state.realmBaseline) was visited before the quest and does
//     not count;
//   - each fresh realm counts exactly once: re-entering a counted
//     realm never recounts (it stands in state.realmCounted);
//   - DEATH mid-quest (the pinned reading): beginLife() resets
//     visitedLife, but per-quest progress is the record (the
//     design section 2 / gap G4 discipline) \u2014 progress already
//     counted is KEPT, the baseline is NOT re-snapshotted, and a
//     realm re-visited after a death does not recount, because it
//     is already in the quest's counted set.
// state.progress IS the counted set's size (the places form).
// Returns true when progress moved (the glue persists + repaints).
export function qgRecordRealmVisit(state, realmId) {
  if (!state || !state.active) return false;
  const giver = giverById(state.active);
  if (!giver || giver.counter !== "realms") return false;
  if (typeof realmId !== "string" || !realmId) return false;
  if (realmId === "workshop") return false; // visitedLife's own exclusion, pinned
  if (realmId === giver.realm) return false; // Nova Prime itself never counts
  if (!Array.isArray(state.realmBaseline)) state.realmBaseline = [];
  if (state.realmBaseline.includes(realmId)) return false; // visited before the quest
  if (!Array.isArray(state.realmCounted)) state.realmCounted = [];
  if (state.realmCounted.includes(realmId)) return false; // already counted this quest
  state.realmCounted.push(realmId);
  state.progress = state.realmCounted.length;
  return true;
}

// ---------- defeats progress (S3: Mytheon) ---------------------------------
// Record one monster defeat. Counts ONLY while a defeats quest is
// active (kills before the quest starts never count, and kills while
// another giver's quest is active never count). EVERY monster kind
// counts \u2014 wisp and guardian included: the quest's word is
// "monsters", and the killed branches are the only seam (gap G1:
// state.wispKills is wisp-only and is NOT this counter; defeats
// charge no flux in shipped code, and none is wired here \u2014 the
// reward stays the score inscription). No double count: the glue
// calls this from the two killed branches ONLY, those branches are
// parallel and never chained (a held strike's tryStrike() never
// funnels through applyStrikeHit(); a dash kill never re-enters
// tryStrike()), and sub.strikeMonster() returns true exactly once
// per monster (its !m.alive guard in world.js), so one kill reaches
// exactly one branch exactly once. Returns true when progress moved
// (the glue persists + repaints).
// The realm predicate on defeat progress (S7, EE 1590 \u2014 built in
// its general form now, because S8's Grok slice needs the third):
//   "any"          every kill counts (Mytheon \u2014 also the reading
//                  when a defeats giver names no rule at all)
//   "not:<realmId>"  kills in that realm do NOT count; kills in
//                  every other realm do (Theia: "not:nova")
//   "only:<realmId>" only kills in that realm count (Grok, S8)
// The realm a kill is judged by is the monster's own realm
// (m.realmId), read at the kill site \u2014 the same source S3's seam
// already had in scope (recon section 4). An unrecognised rule
// form counts NOTHING: a misspelled rule must fail visibly (a
// quest that never readies), never silently count every kill.
export function qgRealmRuleAllows(rule, realmId) {
  if (rule == null || rule === "any") return true;
  if (typeof rule !== "string") return false;
  if (rule.startsWith("not:")) return realmId !== rule.slice(4);
  if (rule.startsWith("only:")) return realmId === rule.slice(5);
  return false;
}

// Record one defeat: as S3, plus the giver's realm rule applied to
// the kill's realm (realmId \u2014 the monster's m.realmId at the kill
// site, passed by the glue). A kill the rule excludes counts
// nothing and moves nothing.
export function qgRecordDefeat(state, kind, realmId) {
  if (!state || !state.active) return false;
  const giver = giverById(state.active);
  if (!giver || giver.counter !== "defeats") return false;
  if (!qgRealmRuleAllows(giver.realmRule, realmId)) return false;
  state.progress = (state.progress || 0) + 1;
  return true;
}

// ---------- materials progress (S5: Elestria) ------------------------------
// The gains of one named material while the quest runs (0 if none).
export function qgMaterialGain(state, block) {
  if (!state || !state.matGains) return 0;
  const v = state.matGains[block];
  return Number.isFinite(v) ? Math.max(0, Math.floor(v)) : 0;
}

// Is the active quest's target met? For every kind before S5 that is
// the single progress value reaching the target; for a materials
// quest BOTH named materials must have reached their own targets \u2014
// 10 stone alone never completes it, and neither does 1 crystal.
export function qgQuestReady(state, giver) {
  if (!state || !giver) return false;
  if (giver.counter === "ordered-meet") {
    // The full sequence, in order, and never spent on the way.
    return !state.orderedSpent && (state.progress || 0) >= giver.target;
  }
  if (giver.counter === "materials") {
    return (giver.materials || []).every((m) => qgMaterialGain(state, m.block) >= m.target);
  }
  return (state.progress || 0) >= giver.target;
}

// Record one chisel yield. Counts ONLY while a materials quest
// naming that BLOCK id is active, and only the yield event itself:
// gains before the quest starts never count (no quest is active),
// other materials never count, and because progress is the gains
// themselves \u2014 never the pack's holdings \u2014 spending, placing, or
// selling a gathered material mid-quest does not reduce it. The
// glue calls this ONLY from tryChisel()'s yield (the two
// addMaterial() sites' aggregated `yielded` record); tryShapeStrike()
// yields nothing in shipped code and calls nothing here (gap G6).
// state.progress mirrors the capped sum of the named gains, so the
// generic machinery (load clamp, HUD min) stays truthful. Returns
// true when progress moved (the glue persists + repaints).
export function qgRecordMaterial(state, block, n, realmId) {
  if (!state || !state.active) return false;
  const giver = giverById(state.active);
  if (!giver || giver.counter !== "materials") return false;
  const entry = (giver.materials || []).find((m) => m.block === Number(block));
  if (!entry) return false;
  // S9 (EE 1594): a giver naming a realm SET (giver.realms) counts
  // yields only in those realms - the glue passes the fox's realm
  // (state.realm at the yield site, recon section 5). A giver
  // naming no set (Elestria) counts in every realm, exactly as S5
  // built her. A call that names no realm counts nothing for a
  // set-giver: an unknown realm must fail visibly (a quest that
  // never readies), never silently count everywhere.
  if (Array.isArray(giver.realms) && giver.realms.length && !giver.realms.includes(realmId)) return false;
  const add = Math.floor(Number(n) || 0);
  if (!(add > 0)) return false;
  if (!state.matGains || typeof state.matGains !== "object") state.matGains = {};
  state.matGains[entry.block] = qgMaterialGain(state, entry.block) + add;
  state.progress = (giver.materials || []).reduce(
    (sum, m) => sum + Math.min(qgMaterialGain(state, m.block), m.target), 0);
  return true;
}

// ---------- ordered-meet progress (S6: Penelope) ---------------------------
// THE PINNED EDGE READING (EE 1586, flagged in the S6 MR for Will):
// progress is the sequence of FIRST-MEET events while the quest is
// active \u2014 first-meet(A), then first-meet(B). A first meeting is
// unrepeatable (the grants set only grows, and only on a first
// meeting), so if B's first meeting happens before A's \u2014 during
// the quest, or before it (see qgOrderedAcceptCheck) \u2014 that
// meeting is SPENT: the word cannot be carried to an already-met B
// in order, the quest can never ready this run, and it stays
// active in that graceful state (the completion check simply
// never fires) rather than inventing a reset mechanic. The same
// holds if A was already met before the quest: A's leg can never
// fire in sequence either.
// Record one first meeting. Counts ONLY while an ordered-meet
// quest is active, and only the two named characters: A advances
// leg one; B advances leg two ONLY after A; B before A marks the
// quest spent (state changed, so true \u2014 the glue persists and
// the HUD repaints to the spent line); every other character, and
// every event after the sequence completes or is spent, counts
// nothing. Returns true when the record changed.
export function qgRecordOrderedMeet(state, characterId) {
  if (!state || !state.active) return false;
  const giver = giverById(state.active);
  if (!giver || giver.counter !== "ordered-meet") return false;
  if (state.orderedSpent) return false;
  if (!Array.isArray(state.orderedMet)) state.orderedMet = [];
  if (state.orderedMet.length === 0) {
    if (characterId === giver.meetA.id) {
      state.orderedMet.push(characterId);
      state.progress = 1;
      return true;
    }
    if (characterId === giver.meetB.id) {
      state.orderedSpent = true; // B met out of order: the meeting is spent
      return true;
    }
    return false;
  }
  if (state.orderedMet.length === 1) {
    if (characterId === giver.meetB.id) {
      state.orderedMet.push(characterId);
      state.progress = 2;
      return true;
    }
    return false;
  }
  return false;
}

// The accept-time half of the pinned reading: the glue calls this
// once, right after qgAccept succeeds, with the live grants
// record. If A or B is ALREADY home when the quest is accepted,
// their first meetings already happened \u2014 before the quest, out
// of its order \u2014 so the word is spent from the start. The offer
// still fires and the quest still accepts; it simply can never
// ready, and the HUD's spent line says why. Returns true when the
// record changed.
export function qgOrderedAcceptCheck(state, grants) {
  if (!state || !state.active || state.orderedSpent) return false;
  const giver = giverById(state.active);
  if (!giver || giver.counter !== "ordered-meet") return false;
  if (!grants || typeof grants !== "object") return false;
  if (grants[giver.meetA.id] == null && grants[giver.meetB.id] == null) return false;
  state.orderedSpent = true;
  return true;
}

// ---------- composed beat text (S6: Penelope) ------------------------------
// Penelope's lines name A and B, and those names live ONLY in her
// registry entry above (one definition site) \u2014 so her offer and
// completion texts are composed here from the definition at fire
// time, the way collectBeatText composes a meeting toast from the
// character's registry record. No static BEAT_LINES copy of her
// lines exists in game3.js to drift from the definition. Returns
// null for every other giver: their lines are static BEAT_LINES
// entries, as shipped.
export function qgComposedBeatText(giver, kind) {
  if (!giver || giver.counter !== "ordered-meet") return null;
  if (kind === "offer") {
    return `${giver.name}: I am the letter keeper who remembers who promised to meet whom and which invitations are still unanswered. A word is waiting to travel, Fox \u2014 meet ${giver.meetA.name} first, then carry it to ${giver.meetB.name}, and come back to me.`;
  }
  if (kind === "complete") {
    return `${giver.name}: You met ${giver.meetA.name} first, and then the word reached ${giver.meetB.name} \u2014 in that order, as a letter should travel. Thank you, Fox \u2014 one less invitation left unanswered.`;
  }
  return null;
}

// ---------- companion offer / completion (S-Joi, EE 1599: Joi) -------------
// Joi's two seams differ from every standing giver's (design 6.2,
// recon section 10): there is no approach \u2014 she is already with
// the fox \u2014 so her OFFER hangs on the companion surface's own
// gate and her COMPLETION fires from the meeting seam itself, with
// no return-to-giver step and no proximity to anything.
//
// THE OFFER TRIGGER, pinned: qgJoiOfferFires is true exactly when
//   (a) the companion surface is LIVE \u2014 the handover is complete
//       (the banterLive gate: banter goes live when the guide
//       hands the game over, or is dismissed), and the fox is
//       in-world: not dead, not on the splash, no menu open (the
//       gate the hum slice reads, game3.js humTick/banterFire);
//   (b) NO giver-quest is active \u2014 the one-active rule binds her
//       too: while a standing giver's quest runs, her offer waits,
//       and it may fire when the slot frees (this function simply
//       reads true again on a later tick); while HER quest runs,
//       state.active is "joi" and this reads false;
//   (c) her quest is not completed \u2014 a completed Joi never
//       offers again (unlike a standing giver, whose repeat runs
//       the approach can re-offer; she has no approach, so a
//       repeat would be an uninvited interruption).
// Once-ness: the decision is level-true only in the pre-accept
// window \u2014 the glue accepts in the same tick it fires
// (qgAccept sets state.active), so the window closes in that tick
// and the beat plays exactly once; the glue's session latch is
// the second guard. Meetings before the offer never count:
// qgAccept captures the grants baseline at the accept tick, the
// S1 delta rule, unchanged.
export function qgJoiOfferFires(state, gate) {
  if (!state || !gate) return false;
  if (!gate.live) return false; // the handover is not complete
  if (gate.dead || gate.splash || gate.menu) return false; // not in-world
  if (state.active) return false; // any quest active: hers waits
  if (!giverById("joi")) return false;
  if ((state.completed || []).includes("joi")) return false;
  return true;
}

// THE COMPLETION TRIGGER, pinned: her quest is active and the
// meetings progress (the grants delta, folded by qgSyncProgress
// at the meeting seam) has reached the target. Nothing else is
// consulted \u2014 no giver position, no realm, no proximity: she
// is already there when the second friend comes home, so the
// completion fires in the same tick the progress lands.
export function qgJoiCompleteReady(state) {
  if (!state || state.active !== "joi") return false;
  const giver = giverById("joi");
  return !!giver && qgQuestReady(state, giver);
}

// ---------- the HUD line -----------------------------------------------------
// updateObjective()'s priority, pinned: the Heart quest's free
// state (sub.questDone) first, then the active giver quest, then
// the guide chain — the guide still carries first-time players
// whenever no giver quest is active.
export function qgObjectiveChoice(questDone, hasActiveGiverQuest) {
  if (questDone) return "free";
  if (hasActiveGiverQuest) return "giver";
  return "guide";
}

// The active quest's HUD line, in the guide chain's phrasing style
// ("Objective: " + a short doing-words line). Null when free.
export function giverObjectiveText(state) {
  if (!state || !state.active) return null;
  const giver = giverById(state.active);
  if (!giver) return null;
  if (giver.counter === "places") {
    return `Objective: ${giver.name} — visit the named places: ${Math.min(state.progress, giver.target)} of ${giver.target} places`;
  }
  if (giver.counter === "materials" && giver.id === "argon") {
    const m = (giver.materials || [])[0] || { block: 0, target: 0 };
    return `Objective: ${giver.name} \u2014 read the seam, chisel out sandstone in Logos Prime or Delta Wood: ${Math.min(qgMaterialGain(state, m.block), m.target)} of ${m.target} dug`;
  }
  if (giver.counter === "materials") {
    const parts = (giver.materials || []).map(
      (m) => `${m.name} ${Math.min(qgMaterialGain(state, m.block), m.target)} of ${m.target}`);
    return `Objective: ${giver.name} \u2014 gather for the grove, chisel out: ${parts.join(", ")}`;
  }
  if (giver.counter === "ordered-meet") {
    if (state.orderedSpent) {
      return `Objective: ${giver.name} \u2014 the word for ${giver.meetB.name} can no longer be carried in order; the letter waits with ${giver.name}`;
    }
    if ((state.progress || 0) >= 1) {
      return `Objective: ${giver.name} \u2014 carry word to ${giver.meetB.name}`;
    }
    return `Objective: ${giver.name} \u2014 carry word: meet ${giver.meetA.name} first, then ${giver.meetB.name}`;
  }
  if (giver.counter === "realms") {
    return `Objective: ${giver.name} \u2014 record the roads, first-visit realms beyond Nova Prime: ${Math.min(state.progress, giver.target)} of ${giver.target} found`;
  }
  if (giver.counter === "defeats" && giver.id === "theia") {
    return `Objective: ${giver.name} \u2014 watch between realms, defeat monsters beyond Nova Prime: ${Math.min(state.progress, giver.target)} of ${giver.target} defeated`;
  }
  if (giver.counter === "defeats" && giver.id === "grok") {
    return `Objective: ${giver.name} \u2014 walk the dangerous roads, defeat the monsters gathered in Ashfall Haven: ${Math.min(state.progress, giver.target)} of ${giver.target} defeated`;
  }
  if (giver.counter === "defeats") {
    return `Objective: ${giver.name} — clear the way, defeat the monsters making the roads unsafe: ${Math.min(state.progress, giver.target)} of ${giver.target} defeated`;
  }
  if (giver.id === "joi") {
    return `Objective: ${giver.name} \u2014 bring home friends while she walks with you: ${Math.min(state.progress, giver.target)} of ${giver.target} met`;
  }
  if (giver.id === "emi") {
    return `Objective: ${giver.name} — keep the crossing, meet newcomers and old friends: ${Math.min(state.progress, giver.target)} of ${giver.target} met`;
  }
  return `Objective: ${giver.name} — bring home travelers overdue for Homecoming: ${Math.min(state.progress, giver.target)} of ${giver.target} met`;
}
