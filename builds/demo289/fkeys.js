// ---------- the function-key layer + the action bar (EE 2249) ---------------
// Will (2026-12-02 21:52-21:56 CST, requirements window items 5+6):
// a quick recall to home, displayed prominently; an action bar of
// nine large buttons with bright OLED coloring, configured by
// dragging actions from a setup menu into the slots, with newly
// discovered abilities and power-ups auto-placed into slots; and
// the F1-F12 map, under one governing principle -- all technical /
// non-essential information is hidden until the player presses F2.
//
// This file is the pure half, the way mp.js and economy.js are
// pure: the F-key map as data, the bar's state and its rules, the
// UI scale steps, the pod record, and the chat scroll's line
// format. The game glue (game3.js) owns the DOM, the socket, and
// the crossing; tests drive these functions directly.
//
// The bar's entries are small records:
//   { t: "verb", id }    one of the binding store's verbs
//                        (BINDING_ACTIONS in game3.js -- the glue
//                        passes its ids in for validation)
//   { t: "powerup", id } a discovered powerup kind (ITEM_DEFS)
//   { t: "recall" }      the quick recall home
//   { t: "use" }         use the active powerup (F5's own action)
// The recall BUTTON beside the bar is not a slot: it stands fixed
// and prominent, and no drag can take it away. The nine slots are
// the player's to arrange.

export const WIKI_URL = "https://fox.phext.io/wiki";

// ---------- the F-key map (Will's words, item 6) -----------------------------
export const FKEY_MAP = [
  { code: "F1", id: "wiki", label: "Opens Nova Wiki" },
  { code: "F2", id: "debug", label: "Toggle Debug Info" },
  { code: "F3", id: "view", label: "Toggle 1st/3rd person view" },
  { code: "F4", id: "lookback", label: "Look Back" },
  { code: "F5", id: "powerup", label: "Use Powerup" },
  { code: "F6", id: "uismaller", label: "Make UI Smaller" },
  { code: "F7", id: "uibigger", label: "Make UI Larger" },
  { code: "F8", id: "party", label: "Join Party" },
  { code: "F9", id: "pod", label: "Create Pod" },
  { code: "F10", id: "chat", label: "Open Chat" },
  { code: "F11", id: "fullscreen", label: "Toggle Full Screen" },
  { code: "F12", id: "save", label: "Save Game" },
];
const FKEY_BY_CODE = new Map(FKEY_MAP.map((k) => [k.code, k]));

// The action a function key performs, or null -- only F1..F12 are
// the layer's; every other code falls through to the game's own
// dispatch untouched.
export function fkeyAction(code) {
  const k = FKEY_BY_CODE.get(code);
  return k ? k.id : null;
}
export function fkeyLabel(code) {
  const k = FKEY_BY_CODE.get(code);
  return k ? k.label : null;
}

// ---------- UI scale (F6/F7) ---------------------------------------------------
// Discrete steps, applied to the HUD clusters only (never the 3D
// stage): the element COUNTS the phone caps judge do not change
// with scale -- only their size does.
export const UI_SCALES = [0.8, 0.9, 1, 1.1, 1.25];
export const UI_SCALE_DEFAULT = 1;

export function uiScaleStep(current, dir) {
  const cur = UI_SCALES.includes(current) ? current : UI_SCALE_DEFAULT;
  const i = UI_SCALES.indexOf(cur);
  const j = Math.max(0, Math.min(UI_SCALES.length - 1, i + (dir > 0 ? 1 : dir < 0 ? -1 : 0)));
  return UI_SCALES[j];
}
export function uiScaleAttr(scale) {
  return String(UI_SCALES.includes(scale) ? scale : UI_SCALE_DEFAULT);
}

// ---------- the action bar -----------------------------------------------------
export const BAR_SLOTS = 9;
// The powerup kinds the bar can hold -- the ITEM_DEFS kinds of
// world.js (the unit suite cross-checks this list against
// ITEM_DEFS itself, so the two can never drift apart silently).
export const BAR_POWERUP_KINDS = ["sword", "lance", "swift", "ward", "bright"];

export function barVerb(id) { return { t: "verb", id: String(id) }; }
export function barPowerup(kind) { return { t: "powerup", id: String(kind) }; }
export function barRecall() { return { t: "recall" }; }
export function barUse() { return { t: "use" }; }

export function barEntryEq(a, b) {
  if (!a || !b) return a === b;
  return a.t === b.t && (a.id || null) === (b.id || null);
}

export function newBarState() {
  return { slots: Array(BAR_SLOTS).fill(null), active: null };
}

function barEntryValid(e, knownVerbs) {
  if (!e || typeof e !== "object") return false;
  if (e.t === "recall" || e.t === "use") return true;
  if (e.t === "powerup") return BAR_POWERUP_KINDS.includes(e.id);
  if (e.t === "verb") return !knownVerbs || knownVerbs.includes(e.id);
  return false;
}

// Load a saved bar the way the economy loads its state: known
// entries survive, unknown ones are dropped, garbage is a fresh
// bar. knownVerbs is the glue's BINDING_ACTIONS id list.
export function loadBarState(raw, knownVerbs) {
  const st = newBarState();
  if (!raw || typeof raw !== "object") return st;
  if (Array.isArray(raw.slots)) {
    for (let i = 0; i < BAR_SLOTS; i++) {
      const e = raw.slots[i];
      if (barEntryValid(e, knownVerbs)) {
        st.slots[i] = e.t === "recall" || e.t === "use" ? { t: e.t } : { t: e.t, id: e.id };
      }
    }
  }
  if (typeof raw.active === "string" && BAR_POWERUP_KINDS.includes(raw.active)) {
    st.active = raw.active;
  }
  return st;
}
export function serializeBar(state) {
  return {
    slots: state.slots.map((e) => (e ? { ...e } : null)),
    active: state.active || null,
  };
}

// If the active powerup kind no longer sits in any slot AND was
// not the standing discovery, it stays -- F5 resolves a discovery
// even when the bar is full. Only an explicit removal of the last
// slot holding the kind clears it (barClear / barPlace handle
// that by passing removedEntry here with intent).
function barClone(state) {
  return { slots: state.slots.slice(), active: state.active || null };
}

// Place an entry at idx. Dragging within the bar (fromIdx given)
// swaps the two slots. Placing an entry that already sits in
// another slot moves it -- an action lives in exactly one slot.
// Replacing a slot's last copy of the active powerup kind clears
// the active mark.
export function barPlace(state, idx, entry, fromIdx = null) {
  const st = barClone(state);
  if (!(idx >= 0 && idx < BAR_SLOTS) || !entry) return st;
  const removed = st.slots[idx];
  if (fromIdx !== null && fromIdx !== undefined &&
      fromIdx >= 0 && fromIdx < BAR_SLOTS && fromIdx !== idx) {
    st.slots[idx] = st.slots[fromIdx];
    st.slots[fromIdx] = removed;
  } else {
    const existing = st.slots.findIndex((e) => barEntryEq(e, entry));
    if (existing >= 0 && existing !== idx) st.slots[existing] = null;
    st.slots[idx] = { ...entry };
  }
  if (removed && removed.t === "powerup" && st.active === removed.id &&
      !st.slots.some((e) => e && e.t === "powerup" && e.id === removed.id)) {
    st.active = null;
  }
  return st;
}

export function barClear(state, idx) {
  const st = barClone(state);
  if (!(idx >= 0 && idx < BAR_SLOTS)) return st;
  const removed = st.slots[idx];
  st.slots[idx] = null;
  if (removed && removed.t === "powerup" && st.active === removed.id &&
      !st.slots.some((e) => e && e.t === "powerup" && e.id === removed.id)) {
    st.active = null;
  }
  return st;
}

// Auto-placement: the first empty slot takes the entry. A full bar
// is never overwritten -- placed comes back -1 and the discovery
// is the player's to seat by hand. An entry already seated stays
// where it is (placed = its index).
export function barAutoPlace(state, entry) {
  const existing = state.slots.findIndex((e) => barEntryEq(e, entry));
  if (existing >= 0) return { state, slot: existing };
  const empty = state.slots.findIndex((e) => !e);
  if (empty < 0) return { state, slot: -1 };
  const st = barClone(state);
  st.slots[empty] = { ...entry };
  return { state: st, slot: empty };
}

// A discovery: the powerup takes a slot if one is free, and it
// becomes the active powerup either way -- the thing you just
// found is the thing F5 uses, until you choose another.
export function barDiscover(state, kind) {
  if (!BAR_POWERUP_KINDS.includes(kind)) return { state, slot: -1 };
  const placed = barAutoPlace(state, barPowerup(kind));
  const st = barClone(placed.state);
  st.active = kind;
  return { state: st, slot: placed.slot };
}

// The powerup F5 uses: the marked active kind; failing that, the
// first powerup seated on the bar; failing that, none.
export function barActivePowerup(state) {
  if (state.active && BAR_POWERUP_KINDS.includes(state.active)) return state.active;
  const first = state.slots.find((e) => e && e.t === "powerup");
  return first ? first.id : null;
}

// What "use" does with a powerup kind, in the game's own terms:
// a weapon is used by putting it in hand (the equip action); a
// worn charm works on its own, so using it presents it -- its
// name, its use line, and its live standing. Anything else has
// no use at all.
export function powerupUsePlan(kind) {
  if (kind === "sword" || kind === "lance") return { act: "equip", kind };
  if (kind === "swift" || kind === "ward" || kind === "bright") return { act: "present", kind };
  return { act: "none", kind: kind || null };
}

// The setup menu's entries, in menu order: the two standing
// specials first, then the verbs (the glue passes BINDING_ACTIONS
// as [{id, label}]), then the powerups the fox has discovered
// (the glue passes the owned kinds as [{id, name}]).
export function barMenu(verbs, ownedPowerups) {
  const out = [
    { entry: barRecall(), label: "Recall home", hint: "the quick way home" },
    { entry: barUse(), label: "Use powerup", hint: "what F5 does" },
  ];
  for (const v of verbs || []) {
    out.push({ entry: barVerb(v.id), label: v.label, hint: "an ability" });
  }
  for (const p of ownedPowerups || []) {
    out.push({ entry: barPowerup(p.id), label: p.name, hint: "a powerup you found" });
  }
  return out;
}

// ---------- quick recall -------------------------------------------------------
// Home is Nova Prime -- the origin realm, where Arrival stands.
export const RECALL_REALM = "nova";

// ---------- the pod (F9) ---------------------------------------------------------
// A pod is the party's named muster: created where the fox
// stands, of the foxes actually together at its making, and kept
// in the save. Honesty class (v1, named, MP-1's own): the relay
// carries presence, not pod records -- a pod is this client's
// record of its company, refreshed from the live roster whenever
// its maker asks after the party (F8).
export const POD_NAME_MAX = 24;

export function newPodState() { return { pod: null }; }

function podNameClean(name, fallback) {
  const s = String(name || "").replace(/[|\n\r]/g, " ").trim().slice(0, POD_NAME_MAX);
  return s || fallback;
}

export function podCreate(name, realm, x, z, memberNames, ee) {
  const members = [...new Set((memberNames || []).map((m) => String(m)).filter(Boolean))];
  return {
    pod: {
      name: podNameClean(name, "a pod"),
      realm: String(realm || ""),
      x: Number.isFinite(x) ? x : 0,
      z: Number.isFinite(z) ? z : 0,
      members,
      ee: Number.isFinite(ee) ? ee : 0,
    },
  };
}

export function podRefresh(state, memberNames) {
  if (!state || !state.pod) return state;
  const members = [...new Set((memberNames || []).map((m) => String(m)).filter(Boolean))];
  return { pod: { ...state.pod, members } };
}

export function loadPodState(raw) {
  if (!raw || typeof raw !== "object" || !raw.pod || typeof raw.pod !== "object") {
    return newPodState();
  }
  const p = raw.pod;
  return {
    pod: {
      name: podNameClean(p.name, "a pod"),
      realm: String(p.realm || ""),
      x: Number.isFinite(p.x) ? p.x : 0,
      z: Number.isFinite(p.z) ? p.z : 0,
      members: Array.isArray(p.members) ? p.members.map((m) => String(m)).filter(Boolean) : [],
      ee: Number.isFinite(p.ee) ? p.ee : 0,
    },
  };
}
export function serializePod(state) {
  return state && state.pod ? { pod: { ...state.pod, members: state.pod.members.slice() } }
    : { pod: null };
}

// ---------- chat (F10) -----------------------------------------------------------
// Chat rides the shared chart like everything else: an append-only
// scroll of chat| lines in the registry's next seat (the solver
// holds 1.1.11; chat takes 1.1.12), written through the gateway's
// login-token insert path and read back with select -- the marks
// and tellings discipline. A line is chat|<ee>|<name>|<text>; the
// pipes and newlines that would break the format never reach it.
export const CHAT_COORD = "1.1.1/1.1.12/1.1.1";
export const CHAT_TEXT_MAX = 280;
export const CHAT_SHOW = 8;

export function chatSanitize(text, max = CHAT_TEXT_MAX) {
  return String(text || "").replace(/[|\n\r]+/g, " ").replace(/\s+/g, " ").trim().slice(0, max);
}

export function chatLine(name, text, ee) {
  const n = chatSanitize(name, 32) || "a fox";
  const t = chatSanitize(text);
  if (!t) return null;
  return `chat|${Number.isFinite(ee) ? ee : 0}|${n}|${t}`;
}

export function parseChatScroll(text, limit = CHAT_SHOW) {
  const out = [];
  for (const line of String(text || "").split("\n")) {
    const p = line.split("|");
    if (p.length !== 4 || p[0] !== "chat") continue;
    const ee = Number(p[1]);
    if (!Number.isFinite(ee) || !p[2] || !p[3]) continue;
    out.push({ ee, name: p[2], text: p[3] });
  }
  return limit > 0 ? out.slice(-limit) : out;
}
