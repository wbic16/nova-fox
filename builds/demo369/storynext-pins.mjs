// PORT-STORYNEXT (EE 4877; carries STORY-NEXT, EE 3051) — pins.
// Will, played EE 3046: "storyline needs a direction after the first
// piece of nova heart".
//
// The pins run the played path through the tree's own code. They lift
// the Sliders pull block (PULL_DELAY_MS .. trySandMelt), the Heart-piece
// branch of animate() (sub.checkQuest), updateObjective and, where the
// tree has them, the story glue (persistStory / storyNextArrive /
// storyNoteMelt). They then run it all against a real world.js Subspace,
// with the tree's own questgivers.js loaded as text, so a tree that lacks
// the story exports fails pins by name rather than dying at import.
// Stubs: the clock, doCross (it sets state.realm), LS, the banter
// surface and #objective.
//
// Run on this tree, every pin passes. Run on pristine exo / demo368,
// legs 1-3 FAIL by name and the GUARD (pre-piece flow and the shipped
// slide) PASSES.
//
// runStoryNext(gameUrl) -> { pins: [{ id, ok, note }] }

import { readFileSync } from "node:fs";

const QG_NAMES = [
  "newQuestGiverState", "qgAccept", "qgObjectiveChoice", "giverObjectiveText",
  "STORY_LS_KEY", "HEART_PIECES_TOTAL", "STORY_QUEST_SAND_WEAVING", "newStoryState",
  "loadStoryState", "storyHandOverFires", "storyHandOver", "storyRecordMelt",
  "storyHandOverText", "storyObjectiveText",
];
function loadQg(src) {
  const body = src.replace(/^import .*$/gm, "").replace(/^export /gm, "") +
    "\nreturn {" + QG_NAMES.map((n) => `${n}: typeof ${n} === "undefined" ? undefined : ${n}`).join(", ") + "};";
  return new Function(body)();
}
function fnSrc(src, name) {
  const a = src.indexOf("function " + name + "(");
  if (a < 0) return "";
  let i = src.indexOf("{", a), depth = 0;
  for (; i < src.length; i++) {
    if (src[i] === "{") depth++;
    else if (src[i] === "}" && --depth === 0) break;
  }
  return src.slice(a, i + 1);
}
function liftPull(src) {
  const a = src.indexOf("const PULL_DELAY_MS = ");
  const b = src.indexOf("function trySandMelt()", a);
  if (a < 0 || b < 0) throw new Error("pull block anchors not found");
  return src.slice(a, b);
}
function liftQuestBranch(src) {
  const head = "    if (sub.checkQuest(bx, Math.floor(state.pos.y), bz) ||";
  const a = src.indexOf(head);
  if (a < 0) throw new Error("quest branch anchor not found");
  let i = src.indexOf("{", a), depth = 0;
  for (; i < src.length; i++) {
    if (src[i] === "{") depth++;
    else if (src[i] === "}" && --depth === 0) break;
  }
  return src.slice(a, i + 1);
}

function makeHarness(gameSrc, QG, W, opts = {}) {
  const clock = { t: 0 };
  const crosses = [], said = [], lsSet = [], toasts = [];
  const objective = { textContent: "" };
  const state = { dead: false, transit: null, slidersPull: null, realm: opts.realm || "nova",
    pos: { x: 8.5, y: 0, z: 8.5 }, gravDir: 1, hp: 1, maxHp: 10, guideDone: true };
  const sub = new W.Subspace();
  if (opts.questDone) sub.questDone = true;
  const qgState = opts.qgState || QG.newQuestGiverState();
  const blank = () => ({});
  const sfx = new Proxy({}, { get: () => blank });
  let api = null;
  const lsStore = new Map(Object.entries(opts.ls || {}));
  const stubs = {
    state, sub, sfx, qgState,
    performance: { now: () => clock.t },
    doCross: (dest) => { crosses.push({ dest, t: clock.t }); state.realm = dest.realmId; },
    toast: (text) => toasts.push(text),
    banterSay: (line) => said.push(line),
    $: (id) => (id === "objective" ? objective : { textContent: "", style: {} }),
    LS: { get: (k, d) => (lsStore.has(k) ? JSON.parse(JSON.stringify(lsStore.get(k))) : d),
      set: (k, v) => { lsStore.set(k, v); lsSet.push([k, JSON.parse(JSON.stringify(v))]); } },
    keyName: () => "\\", BIND: { sandMelt: "Backslash" },
    guideCurrent: () => null,
    syncHud: () => api && api.updateObjective(), // the HUD sync re-reads the objective, as syncHud does
    BEAT_LINES: new Proxy({}, { get: () => "" }),
    PHEIGHT: 1.8,
  };
  for (const n of QG_NAMES) if (QG[n] !== undefined) stubs[n] = QG[n];
  const env = new Proxy(stubs, {
    has: () => true,
    get: (t, k) => k === Symbol.unscopables ? undefined
      : k in t ? t[k] : k in globalThis ? globalThis[k] : blank,
    set: (t, k, v) => { t[k] = v; return true; },
  });
  // The story record, initialised the way the tree does it when it has one.
  const storyInit = /let storyState = loadStoryState\(LS\.get\(STORY_LS_KEY, null\)\);/.test(gameSrc)
    ? "let storyState = loadStoryState(LS.get(STORY_LS_KEY, null));" : "let storyState = undefined;";
  const glue = ["persistStory", "storyNextArrive", "storyNoteMelt"].map((n) => fnSrc(gameSrc, n)).join("\n");
  const body = "with (env) {\n" + storyInit + "\n" + glue + "\n" + fnSrc(gameSrc, "updateObjective") + "\n" +
    liftPull(gameSrc) +
    "\nreturn { PULL_DELAY_MS, slidersPullStep, onMonsterDefeated, updateObjective,\n" +
    "  storyNoteMelt: typeof storyNoteMelt === 'function' ? storyNoteMelt : null,\n" +
    "  get story() { return storyState; },\n" +
    "  quest: function (bx, bz) {\n" + liftQuestBranch(gameSrc) + "\n  } };\n}";
  api = new Function("env", body)(env);
  return {
    clock, crosses, said, lsSet, lsStore, toasts, objective, state, sub, api,
    at(t) { clock.t = t; api.slidersPullStep(t); },
    defeatGuardian(t) { clock.t = t; api.onMonsterDefeated({ kind: "guardian" }); },
    takePiece(t) {
      clock.t = t;
      const d = W.DUNGEON.deepStone;
      state.pos = { x: d.x + 0.5, y: d.y, z: d.z + 0.5 };
      api.quest(d.x, d.z);
    },
  };
}

export async function runStoryNext(gameUrl) {
  const gameSrc = readFileSync(gameUrl, "utf8");
  const QG = loadQg(readFileSync(new URL("questgivers.js", gameUrl), "utf8"));
  const W = await import(new URL("world.js", gameUrl).href);
  const pins = [];
  const pin = (id, fn) => {
    let ok = false, note = "";
    try { const r = fn(); ok = r === true || (r && r.ok === true); note = (r && r.note) || ""; }
    catch (e) { note = "threw: " + e.message; }
    pins.push({ id, ok, note });
  };
  const delay = makeHarness(gameSrc, QG, W).api.PULL_DELAY_MS;
  // The played path: take the Heart piece, let the pull mature, land.
  const play = (opts) => {
    const h = makeHarness(gameSrc, QG, W, opts);
    const t0 = 500;
    h.takePiece(t0);
    h.api.updateObjective();
    const beforeLanding = h.objective.textContent;
    h.at(t0 + delay);
    return { h, beforeLanding };
  };

  // PIN-SN-1: the landing after the first piece turns the objective to the sand-weaving direction.
  pin("PIN-SN-1: after the first Heart piece the Sliders pull lands the fox in Best Willow, and on that landing #objective turns to the sand-weaving direction. It names where (Best Willow), what to do there (find sand and melt it), what for (sand weaving, the way to the next Heart piece) and the count (Heart 1 of 11). Joy hands it over once, on her banter surface, naming the 11-piece frame", () => {
    const { h } = play();
    const line = h.objective.textContent;
    const joy = h.said.filter((l) => l && l.id === "STORY-next-handover");
    const ok = h.crosses.length === 1 && h.state.realm === "willow" &&
      line.startsWith("Objective: Joy") && line.includes("in Best Willow") && line.includes("melt it [\\]") &&
      line.includes("sand weaving") && line.includes("next Heart piece") && line.includes("Heart 1 of 11") &&
      joy.length === 1 && joy[0].text.includes("1 of 11") && joy[0].text.includes("every realm") &&
      joy[0].text.includes("Best Willow");
    return { ok, note: `realm=${h.state.realm} crosses=${h.crosses.length} joy=${joy.length} objective="${line}"` };
  });

  // PIN-SN-2: the quest is a real tracked state on arrival — persisted, reloadable, advancing, never re-handed.
  pin("PIN-SN-2: on arrival the sand-weaving quest is a real tracked state ({pieces:1, quest:\"sand-weaving\", step:\"find-sand\"}), persisted under nova-phox-story and cleared by a new game. A reload that has lost questDone still reads the story line. A melt elsewhere does not count; a flowing melt in Best Willow advances find-sand to weave (wired on trySandMelt's flowing branch only). A second landing never re-hands", () => {
    const { h } = play();
    const st = h.api.story;
    const handed = !!st && st.quest === "sand-weaving" && st.step === "find-sand" && st.pieces === 1;
    const persisted = h.lsSet.length >= 1 && h.lsSet[0][0] === "nova-phox-story" && h.lsSet[0][1].quest === "sand-weaving";
    const ngk = gameSrc.slice(gameSrc.indexOf("const NEW_GAME_KEYS"), gameSrc.indexOf("];", gameSrc.indexOf("const NEW_GAME_KEYS")));
    const cleared = ngk.includes('"nova-phox-story"');
    // reload: questDone is not persisted; the story record is
    const r = makeHarness(gameSrc, QG, W, { ls: { "nova-phox-story": h.lsStore.get("nova-phox-story") } });
    r.api.updateObjective();
    const reloaded = r.objective.textContent.includes("sand weaving") && r.objective.textContent.includes("Heart 1 of 11");
    // the first step
    h.state.realm = "nova"; h.api.storyNoteMelt && h.api.storyNoteMelt();
    const stayed = h.api.story && h.api.story.step === "find-sand";
    h.state.realm = "willow"; h.api.storyNoteMelt && h.api.storyNoteMelt();
    const advanced = h.api.story && h.api.story.step === "weave" && h.objective.textContent.includes("sand weaving is next");
    const melt = fnSrc(gameSrc, "trySandMelt");
    const flowAt = melt.indexOf('"the sand melts — and flows"'), elseAt = melt.indexOf("} else {", melt.indexOf("if (r.changed.length)"));
    const noteAt = melt.indexOf("storyNoteMelt();");
    const wired = noteAt > melt.indexOf("if (r.changed.length)") && noteAt < flowAt && flowAt < elseAt;
    // a second landing (a later willow crossing with the piece taken) never re-hands
    const saidBefore = h.said.length;
    h.state.realm = "nova"; h.state.slidersPull = { at: 0 }; h.at(99999);
    const noRehand = h.api.story && h.api.story.step === "weave" && h.said.length === saidBefore;
    return { ok: handed && persisted && cleared && reloaded && stayed && advanced && wired && noRehand,
      note: `handed=${handed} persisted=${persisted} newGameClears=${cleared} reload=${reloaded} elsewhereStays=${stayed} willowAdvances=${advanced} meltWired=${wired} noRehand=${noRehand}` };
  });

  // PIN-SN-3: the 11-piece frame is legible at this moment, and the story line outranks a giver line.
  pin("PIN-SN-3: the 11-piece frame is made legible at the landing. The canon count HEART_PIECES_TOTAL is 11, Joy's line names \"1 of 11\" and \"one in every realm\" with each realm's keeper, and #objective carries a standing \"Heart n of 11\" count. Once handed, the story line outranks an active giver quest (Joy's own first-link line)", () => {
    const total = QG.HEART_PIECES_TOTAL === 11;
    const q = QG.newQuestGiverState(); QG.qgAccept(q, "joi", 0);
    const { h } = play({ qgState: q });
    const line = h.objective.textContent;
    const joy = h.said.find((l) => l && l.id === "STORY-next-handover");
    const framed = !!joy && /There is one in every realm, and each realm's keeper guards its own/.test(joy.text);
    const outranks = line.includes("Heart 1 of 11") && !line.includes("bring home friends");
    return { ok: total && framed && outranks, note: `total=${QG.HEART_PIECES_TOTAL} framed=${framed} objective="${line}"` };
  });

  // PIN-SN-G (GUARD): pre-piece play is unchanged, and the shipped slide (SLIDE-ON-PICKUP) is unbroken.
  pin("PIN-SN-G (GUARD): pre-piece play reads exactly as shipped. #objective shows the guide's finished line and Joy's first-link giver line; a Guardian defeat alone never pulls and leaves the objective untouched; at the pickup, before the landing, the shipped free line stands. The slide (SLIDE-ON-PICKUP) still crosses exactly once to Best Willow at PULL_DELAY_MS after the pickup", () => {
    const g = makeHarness(gameSrc, QG, W); g.api.updateObjective();
    const guideLine = g.objective.textContent === "Objective: the Deep Stone, east of Arrival";
    const q = QG.newQuestGiverState(); QG.qgAccept(q, "joi", 0);
    const j = makeHarness(gameSrc, QG, W, { qgState: q }); j.api.updateObjective();
    const joyLine = j.objective.textContent === QG.giverObjectiveText(q) && j.objective.textContent.includes("0 of 2 met");
    const d = makeHarness(gameSrc, QG, W); d.defeatGuardian(0);
    for (const t of [1000, delay, 2 * delay, 60000]) d.at(t);
    d.api.updateObjective();
    const defeatOnly = d.crosses.length === 0 && d.objective.textContent === "Objective: the Deep Stone, east of Arrival" && d.said.length === 0;
    const { h, beforeLanding } = play();
    const free = beforeLanding === "The map is yours now. Explore.";
    const slide = h.crosses.length === 1 && h.crosses[0].t === 500 + delay && h.crosses[0].dest.realmId === "willow";
    return { ok: guideLine && joyLine && defeatOnly && free && slide,
      note: `guide=${guideLine} joyFirstLink=${joyLine} defeatOnly=${defeatOnly} preLandingFree=${free} slide=${slide} ("${j.objective.textContent}")` };
  });

  return { pins };
}
