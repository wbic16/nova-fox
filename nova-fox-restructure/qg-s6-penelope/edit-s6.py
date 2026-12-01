#!/usr/bin/env python3
# S6 Penelope edits for builds/demo118 (hub worktree ~/nf-qg-s6).
# Exact-match replacements; every anchor must hit exactly once.
import pathlib, sys

ROOT = pathlib.Path.home() / "nf-qg-s6" / "builds" / "demo118"

def edit(fname, pairs):
    p = ROOT / fname
    t = p.read_text(encoding="utf-8")
    for old, new in pairs:
        n = t.count(old)
        if n != 1:
            print(f"FAIL {fname}: anchor hit {n}x: {old[:70]!r}")
            sys.exit(1)
        t = t.replace(old, new)
    p.write_text(t, encoding="utf-8")
    print(f"OK {fname}: {len(pairs)} edits")

# ---------------- questgivers.js ----------------
qg = []

# 1. Penelope registry entry, after Elestria's entry (end of QUEST_GIVERS).
qg.append((
"""    completeDetail: "a quest is completed: gather for the grove \\u2014 stone and crystal freed by the chisel, gathered",
  },
];""",
"""    completeDetail: "a quest is completed: gather for the grove \\u2014 stone and crystal freed by the chisel, gathered",
  },
  {
    id: "penelope",
    name: "Penelope",
    role: "The letter keeper who remembers who promised to meet whom and which invitations are still unanswered.",
    realm: "nova", // Nova Prime, by the telling door (design 6.2)
    bx: 13, bz: 12, // her OWN cell by the telling door: two cells south
    // of the door's cell (13, 10), where the Bard stands \\u2014 near the
    // door, not on his cell, and south of the door so she does not
    // block its west face, where the fox comes from Arrival. Like
    // the Bard at the door cell she stands on the door ground the
    // design names; her centre (13.5, 12.5) is 6.4 from the spawn
    // point (8.5, 8.5), outside QG_MEET_RANGE, so her offer fires
    // on approach, never at spawn.
    target: 2, // the two ordered meetings themselves: A, then B
    counter: "ordered-meet", // sequential first meetings via
    // collectMeet() (gap G4: no message-carrying mechanic exists
    // \\u2014 the A\\u2192B order lives in per-quest progress, orderedMet)
    // A and B: the first two Homecoming registry characters whose
    // home realm is Nova Prime, in registry order, read back live
    // at EE 1586 from the registry the game itself reads (index
    // 1.1.1/1.1.6/1.1.1; records at 1.1.1/1.2.1/1.1.<k> \\u2014 see the
    // S6 MR entry for the read-back evidence). k = the registry
    // index's entry number; id = the character id progress keys
    // on; name = the record's name field, verbatim. These are the
    // ONLY copies of the names in the game: her beat texts and HUD
    // lines are composed from this entry at fire time.
    meetA: { k: 2, id: "elestria", name: "Elestria" },
    meetB: { k: 7, id: "penelope-emberi-mirrorborn", name: "Penelope Emberi Mirrorborn" },
    offerBeat: "BEAT-giver-penelope-offer",
    completeBeat: "BEAT-giver-penelope-complete",
    completeDetail: "a quest is completed: carry word \\u2014 the letter keeper's word, carried in order",
  },
];"""))

# 2. State shape: ordered fields.
qg.append((
"""export function newQuestGiverState() {
  return { active: null, progress: 0, baseline: 0, offered: [], completed: [], places: [], matBaseline: {}, matGains: {} };
}""",
"""export function newQuestGiverState() {
  return { active: null, progress: 0, baseline: 0, offered: [], completed: [], places: [], matBaseline: {}, matGains: {}, orderedMet: [], orderedSpent: false };
}"""))

# 3. Load: sanitise ordered fields + prefix discipline + no-active reset.
qg.append((
"""  st.matBaseline = qgCleanMatRecord(raw.matBaseline);
  st.matGains = qgCleanMatRecord(raw.matGains);""",
"""  st.matBaseline = qgCleanMatRecord(raw.matBaseline);
  st.matGains = qgCleanMatRecord(raw.matGains);
  if (Array.isArray(raw.orderedMet)) {
    st.orderedMet = [...new Set(raw.orderedMet.filter((id) => typeof id === "string"))];
  }
  st.orderedSpent = raw.orderedSpent === true;"""))

qg.append((
"""  const ag = st.active ? giverById(st.active) : null;
  if (ag && ag.counter === "places") st.progress = st.places.length;
  if (!st.active) { st.progress = 0; st.baseline = 0; st.places = []; st.matBaseline = {}; st.matGains = {}; }
  return st;""",
"""  const ag = st.active ? giverById(st.active) : null;
  if (ag && ag.counter === "places") st.progress = st.places.length;
  // An ordered-meet record keeps only the valid PREFIX of its
  // giver's sequence ([], [A], or [A, B]) \\u2014 anything past the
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
  if (!st.active) { st.progress = 0; st.baseline = 0; st.places = []; st.matBaseline = {}; st.matGains = {}; st.orderedMet = []; st.orderedSpent = false; }
  return st;"""))

# 4. qgAccept: reset ordered fields per accept.
qg.append((
"""  state.matBaseline = qgCleanMatRecord(materialsCounts);
  state.matGains = {};
  state.places = []; // snapshot semantics: nothing visited before counts""",
"""  state.matBaseline = qgCleanMatRecord(materialsCounts);
  state.matGains = {};
  state.orderedMet = []; // S6: no meeting before the quest counts
  state.orderedSpent = false;
  state.places = []; // snapshot semantics: nothing visited before counts"""))

# 5. qgComplete: clear ordered fields.
qg.append((
"""  state.active = null;
  state.progress = 0;
  state.baseline = 0;
  state.places = [];
  state.matBaseline = {};
  state.matGains = {};
  return { done: true, firstTime };""",
"""  state.active = null;
  state.progress = 0;
  state.baseline = 0;
  state.places = [];
  state.matBaseline = {};
  state.matGains = {};
  state.orderedMet = [];
  state.orderedSpent = false;
  return { done: true, firstTime };"""))

# 6. qgQuestReady: ordered-meet case.
qg.append((
"""export function qgQuestReady(state, giver) {
  if (!state || !giver) return false;
  if (giver.counter === "materials") {""",
"""export function qgQuestReady(state, giver) {
  if (!state || !giver) return false;
  if (giver.counter === "ordered-meet") {
    // The full sequence, in order, and never spent on the way.
    return !state.orderedSpent && (state.progress || 0) >= giver.target;
  }
  if (giver.counter === "materials") {"""))

# 7. New section: ordered-meet progress + composed beat text,
#    inserted before the HUD section header.
qg.append((
"""// ---------- the HUD line -----------------------------------------------------""",
"""// ---------- ordered-meet progress (S6: Penelope) ---------------------------
// THE PINNED EDGE READING (EE 1586, flagged in the S6 MR for Will):
// progress is the sequence of FIRST-MEET events while the quest is
// active \\u2014 first-meet(A), then first-meet(B). A first meeting is
// unrepeatable (the grants set only grows, and only on a first
// meeting), so if B's first meeting happens before A's \\u2014 during
// the quest, or before it (see qgOrderedAcceptCheck) \\u2014 that
// meeting is SPENT: the word cannot be carried to an already-met B
// in order, the quest can never ready this run, and it stays
// active in that graceful state (the completion check simply
// never fires) rather than inventing a reset mechanic. The same
// holds if A was already met before the quest: A's leg can never
// fire in sequence either.
// Record one first meeting. Counts ONLY while an ordered-meet
// quest is active, and only the two named characters: A advances
// leg one; B advances leg two ONLY after A; B before A marks the
// quest spent (state changed, so true \\u2014 the glue persists and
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
// their first meetings already happened \\u2014 before the quest, out
// of its order \\u2014 so the word is spent from the start. The offer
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
// registry entry above (one definition site) \\u2014 so her offer and
// completion texts are composed here from the definition at fire
// time, the way collectBeatText composes a meeting toast from the
// character's registry record. No static BEAT_LINES copy of her
// lines exists in game3.js to drift from the definition. Returns
// null for every other giver: their lines are static BEAT_LINES
// entries, as shipped.
export function qgComposedBeatText(giver, kind) {
  if (!giver || giver.counter !== "ordered-meet") return null;
  if (kind === "offer") {
    return `${giver.name}: I am the letter keeper who remembers who promised to meet whom and which invitations are still unanswered. A word is waiting to travel, Fox \\u2014 meet ${giver.meetA.name} first, then carry it to ${giver.meetB.name}, and come back to me.`;
  }
  if (kind === "complete") {
    return `${giver.name}: You met ${giver.meetA.name} first, and then the word reached ${giver.meetB.name} \\u2014 in that order, as a letter should travel. Thank you, Fox \\u2014 one less invitation left unanswered.`;
  }
  return null;
}

// ---------- the HUD line -----------------------------------------------------"""))

# 8. giverObjectiveText: ordered-meet branch (before the defeats branch).
qg.append((
"""  if (giver.counter === "defeats") {""",
"""  if (giver.counter === "ordered-meet") {
    if (state.orderedSpent) {
      return `Objective: ${giver.name} \\u2014 the word for ${giver.meetB.name} can no longer be carried in order; the letter waits with ${giver.name}`;
    }
    if ((state.progress || 0) >= 1) {
      return `Objective: ${giver.name} \\u2014 carry word to ${giver.meetB.name}`;
    }
    return `Objective: ${giver.name} \\u2014 carry word: meet ${giver.meetA.name} first, then ${giver.meetB.name}`;
  }
  if (giver.counter === "defeats") {"""))

edit("questgivers.js", qg)

# ---------------- game3.js ----------------
g3 = []

# 1. collectMeet: the first-meeting event feeds the ordered counter.
g3.append((
"""  if (variant !== "first") return null;
  return collectPost(entry, false);""",
"""  if (variant !== "first") return null;
  qgNoteOrderedMeet(entry.id); // EE 1586 (S6): a first meeting is Penelope's counter event, in the order it happens
  return collectPost(entry, false);"""))

# 2. The ordered-meet glue note, after qgNoteMaterial's block
#    (anchor: the qgSyncProgressNow comment header).
g3.append((
"""// Progress rides the grants delta from quest start: fold the live
// count in whenever it moved (persist + repaint the objective).""",
"""// S6 (EE 1586) \\u2014 Penelope's ordered-meet counter (gap G4: NO
// message-carrying mechanic exists \\u2014 the A\\u2192B order lives in
// per-quest progress). The ONLY call site is collectMeet()'s
// first-meeting branch: the event is the first meeting itself,
// which the grants set makes unrepeatable, so the order the fox
// actually meets A and B is the order recorded. The grants-delta
// sync below never moves an ordered-meet quest \\u2014 it is a
// sequence, not a count. The pinned edge reading (B met before A,
// in or before the quest, spends the word; the quest stays active
// and can never ready this run) lives in questgivers.js
// (qgRecordOrderedMeet / qgOrderedAcceptCheck).
function qgNoteOrderedMeet(characterId) {
  if (qgRecordOrderedMeet(qgState, characterId)) {
    persistQuestGivers();
    updateObjective();
  }
}
// Progress rides the grants delta from quest start: fold the live
// count in whenever it moved (persist + repaint the objective)."""))

# 3. giverTick offer branch: accept-time check + composed toast fallback.
g3.append((
"""    if (!qgAccept(qgState, giver.id, qgGrantsCount(collectState.grants), eco.materials)) return null;
    persistQuestGivers();
    playBeat(giver.offerBeat);
    toast(BEAT_LINES[giver.offerBeat], 9000);""",
"""    if (!qgAccept(qgState, giver.id, qgGrantsCount(collectState.grants), eco.materials)) return null;
    qgOrderedAcceptCheck(qgState, collectState.grants); // EE 1586 (S6): a pre-met A or B spends the word at accept
    persistQuestGivers();
    playBeat(giver.offerBeat);
    toast(BEAT_LINES[giver.offerBeat] || qgComposedBeatText(giver, "offer"), 9000);"""))

# 4. giverTick completion branch: composed toast fallback.
g3.append((
"""    persistQuestGivers();
    playBeat(giver.completeBeat);
    toast(BEAT_LINES[giver.completeBeat], 9000);""",
"""    persistQuestGivers();
    playBeat(giver.completeBeat);
    toast(BEAT_LINES[giver.completeBeat] || qgComposedBeatText(giver, "complete"), 9000);"""))

edit("game3.js", g3)
print("ALL EDITS APPLIED")
