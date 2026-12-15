// ROW53TOTA (EE 4740): PIN-R53-* — Presence fix (row 53): the remote
// fox's landing touch (To) and its settling figure (Ta); Sm is
// NOT-LOCATED (no fox class in GROK-1B) and pinned as unlent.
// runRow53ToTa(gameUrl) reads one tree's game3.js (+ world.js) and
// returns { pins }. On pristine demo368 every leg pin (0-3) must
// FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow53ToTa(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  let H = null, Q2 = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES"), j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }
  try {
    const q = block("// Q2-IMPACT-BEGIN", "function impactRecipe(");
    if (q) Q2 = new Function(q + "; return { materialForKind, IMPACT_ACTIONS };")();
  } catch (err) { Q2 = null; }
  let P = null;
  const pure = block("// ROW53TOTA-BEGIN", "// ROW53TOTA-END");
  if (pure && H && Q2) {
    try {
      P = new Function("shapeRecipe", "materialForKind",
        pure + "\nreturn { ROW53_TOTA, ROW53_TOUCH, ROW53_STAGES, row53LandTouchResolve, row53PresenceShapeFrame };")(
        H.shapeRecipe, Q2.materialForKind);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW53TOTA-BEGIN");
  pin("PIN-R53-0: game3.js carries the ROW53TOTA block in the carrier region (after ROW75SOTOSMTATI-END, before stepGrains); its record names row 53, legs To+Ta, and the mpSyncMeshes / buildRemoteFoxMesh landing site",
    !!P && bi > g.indexOf("// ROW75SOTOSMTATI-END") && bi < g.indexOf("function stepGrains(now)") &&
      P.ROW53_TOTA.row === 53 && P.ROW53_TOTA.legs === "To+Ta" &&
      /mpSyncMeshes/.test(P.ROW53_TOTA.site) && /buildRemoteFoxMesh/.test(P.ROW53_TOTA.site));

  let to = false, toNote = "";
  if (P) {
    const a = P.row53LandTouchResolve();
    to = !!a && a.material === Q2.materialForKind("fox") && a.action === "A5" && !!Q2.IMPACT_ACTIONS.A5 &&
      Q2.IMPACT_ACTIONS.A5.name === "landing" && a.force === 0.4 && a.row === "53";
    toNote = a ? `${a.material}/${a.action}/${a.force}` : "none";
  }
  pin("PIN-R53-1: the To leg is the landing's own impact: the landing fox's own material through materialForKind('fox'), the shipped landing envelope A5, force 0.4 — not the So preview tick", to, toNote);

  let ta = false, taNote = "";
  if (P && H) {
    const f0 = P.row53PresenceShapeFrame("Rook", 0), f6 = P.row53PresenceShapeFrame("Rook", 6), f20 = P.row53PresenceShapeFrame("Rook", 20);
    const fig = H.shapeRecipe("figure", { id: "Rook" });
    ta = P.ROW53_STAGES === 12 && !!f0 && !!f6 && !!f20 && !!fig &&
      f0.twelfths === 0 && f0.fill === 0 && f6.twelfths === 6 && Math.abs(f6.fill - 0.5) < 1e-12 &&
      f20.twelfths === 12 && f20.fill === 1 && f20.settled === true && f20.heard === 20 &&
      f6.family === "FIGURE" && f6.family === fig.family && f6.primitive === "figure" && f6.archetype === fig.archetype &&
      f6.verb === "FILL" && P.row53PresenceShapeFrame("Rook", -1) === null && P.row53PresenceShapeFrame("Rook", "x") === null;
    taNote = f6 ? `${f6.family}/${f6.archetype}/${f6.verb} ${f0.twelfths},${f6.twelfths},${f20.twelfths}` : "none";
  }
  pin("PIN-R53-2: the Ta frame is the remote fox's own: a person, GROK-1C FIGURE through shapeRecipe('figure', {id: name}) (the name's archetype), verb FILL one twelfth per state heard since it landed (full at twelve); invalid counts resolve null", ta, taNote);

  const sync = (() => { const i = g.indexOf("function mpSyncMeshes(now) {"); const j = i >= 0 ? g.indexOf("\n}\n", i) : -1; return i >= 0 && j > i ? g.slice(i, j) : ""; })();
  pin("PIN-R53-3: the legs are WIRED on the real mp sync path and DRAWN on the remote fox's own mesh, never data-only: mpSyncMeshes calls row53Presence on the line after the mesh is stood; the first call per mesh sounds row53LandTouch (sfx.impactSound, counted r53Landings, once per frame) and adds the row53 figure sprite to the mesh; later calls count heard states and redraw it when the twelfths change; Sm stays unlent (the ROW53 blocks call no scent resolver); the presence53 / landTouch53 hooks expose the frames",
    sync.includes("    if (!mesh) { mesh = buildRemoteFoxMesh(e.name); mp.meshes.set(e.id, mesh); }\n    row53Presence(e, mesh, now); // ROW53") &&
      g.includes("sfx.stats.r53Landings = (sfx.stats.r53Landings || 0) + 1;") && g.includes("if (now === row53LastLandAt) return null;") &&
      g.includes("if (mesh.add) mesh.add(sp);") && g.includes("row53DrawFigure(ud, frame);") &&
      g.includes("presence53: () => row53PresenceLast || null") && g.includes("landTouch53: () => row53LandTouchLast || null") &&
      !/scentClassFor|scentSurfaceClass|scentClassForBlock|SCENT_CLASSES/.test((block("// ROW53TOTA-BEGIN", "// ROW53TOTA-END") || "").replace(/^\/\/.*$/gm, "") + (block("// ROW53-RUNTIME-BEGIN", "// ROW53-RUNTIME-END") || "").replace(/^\/\/.*$/gm, "")));

  pin("PIN-R53-G (GUARD): row 53's shipped legs stand — M4_ROWS[53] still records seam null, the roster join still sounds the M5b preview once per message, buildRemoteFoxMesh still builds the fox with its glint, and mpSyncMeshes still stands the mesh at mpSampleAt's sample",
    g.includes('53: { fam: "M4-F6", feature: "Presence fix (other foxes)", seam: null, why: "no remote-fox landing event on the client" },') &&
      g.includes('if (evts.joined && evts.joined.length) sfx.uiSound("preview", { value: 0.5 });') &&
      g.includes("g.userData = { glint, glintUntil: 0 };") &&
      g.includes("    if (!mesh) { mesh = buildRemoteFoxMesh(e.name); mp.meshes.set(e.id, mesh); }") &&
      W.scentClassFor("fox") === null);

  return { pins };
}
