// ROW5-SMTA (EE 4769): PIN-R5SMTA-* — World geometry wg7+wg8+wg9
// (row 5): the missing smell->color (Sm) and taste->shape (Ta) legs at
// the wg9 surface -- each gummy bear's own ring: its candy's GROK-1B
// hue class, filled ROUND (FILL) with its wander from home in twelfths
// of the leash.
// runRow5SmTa(gameUrl) reads one tree's game3.js (+ world.js beside
// it) and returns { pins: [{ id, ok, note }] }.
// test3.mjs runs it on this tree (every pin must pass) and on
// pristine demo368 (the base). On demo368 every leg pin (0-3)
// must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow5SmTa(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const wsrc = readFileSync(new URL("./world.js", gameUrl), "utf8");
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  const funcBody = (name) => { const i = g.indexOf(`function ${name}(`); if (i < 0) return ""; const j = g.indexOf("\n}\n", i); return j > i ? g.slice(i, j) : ""; };

  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe, m6FamilyOf };")();
  } catch (err) { H = null; }
  let P = null;
  const pure = block("// ROW5SMTA-BEGIN", "// ROW5SMTA-END");
  if (pure && H) {
    try {
      P = new Function("shapeRecipe", "SCENT_CLASSES", "SCENT_UI_ALPHA_MAX", "scentUiAccent",
        pure + "\nreturn { ROW5_SMTA, ROW5_GUMMY_LEASH, row5HueOf, row5HueClass, row5GummyTwelfths, row5GummyFrame };")(
        H.shapeRecipe, W.SCENT_CLASSES, W.SCENT_UI_ALPHA_MAX, W.scentUiAccent);
    } catch (err) { P = null; }
  }
  const CANDY = Number((/const GUMMY_CANDY_HEX = (0x[0-9a-f]{6});/.exec(g) || [])[1]);
  const bear = (o) => ({ id: 1, kind: "gummy", realmId: "nova", gx: 10, gy: 10, hx: 10, hy: 10, ...o });

  const bi = g.indexOf("// ROW5SMTA-BEGIN");
  pin("PIN-R5SMTA-0: game3.js carries the ROW5SMTA pure block in the carrier region (after ROW103SOTO-END, before ROW104TOTA-BEGIN); its record names row 5, legs Sm+Ta, the wg9 gummy bears (syncGummyMeshes, row5GummyMark, GUMMY_CANDY_HEX, gx/gy vs hx/hy, _gummyTick's leash) as the site; ROW5_GUMMY_LEASH is 6",
    !!P && bi > g.indexOf("// ROW103SOTO-END") && bi < g.indexOf("// ROW104TOTA-BEGIN") &&
      P.ROW5_SMTA.row === 5 && P.ROW5_SMTA.legs === "Sm+Ta" && P.ROW5_GUMMY_LEASH === 6 &&
      /syncGummyMeshes/.test(P.ROW5_SMTA.site) && /row5GummyMark/.test(P.ROW5_SMTA.site) && /GUMMY_CANDY_HEX/.test(P.ROW5_SMTA.site) &&
      /gx,gy vs hx,hy/.test(P.ROW5_SMTA.site) && /_gummyTick's 6-cell leash/.test(P.ROW5_SMTA.site));

  let sm = false, smNote = "";
  if (P) {
    const f = P.row5GummyFrame(bear({}), CANDY);
    const hue = P.row5HueOf(CANDY);
    sm = CANDY === 0xff8fb3 && !!f && Math.round(hue) === 341 && f.scentClass === "S-SWEET" && !W.SCENT_CLASSES["S-SWEET"].state &&
      f.hex === W.SCENT_CLASSES["S-SWEET"].hex && f.alpha === W.SCENT_UI_ALPHA_MAX && f.accent === W.scentUiAccent("S-SWEET", W.SCENT_UI_ALPHA_MAX) &&
      // the hue column decides, not a hand map: inside a band -> that class; a state overlay's band is never chosen; grey -> none
      P.row5HueClass(330) === "S-SWEET" && P.row5HueClass(88) === "S-GROWTH" && P.row5HueClass(3) !== "S-DANGER" && P.row5HueClass(3) !== null &&
      P.row5HueOf(0x808080) === null && P.row5GummyFrame(bear({}), 0x808080) === null &&
      W.scentClassFor("gummy") === null && // the kind table carries no gummy: the class is read from the candy, not re-used
      !/0x[0-9a-f]{6}|#[0-9a-f]{3,6}\b|rgba?\(|"S-[A-Z]+"/i.test(pure.replace(/\/\/.*$/gm, ""));
    smNote = f ? `candy ${CANDY.toString(16)} hue ${hue.toFixed(1)} -> ${f.scentClass} ${f.accent}` : "no frame";
  }
  pin("PIN-R5SMTA-1: the Sm leg reads the bear's own candy colour (GUMMY_CANDY_HEX 0xff8fb3, the hex buildGummyMesh draws) against GROK-1B's hue column: the nearest resting class's band -> S-SWEET (hue 341 vs 326-336); state-marked classes are never chosen, a grey gives none; hex only from SCENT_CLASSES at SCENT_UI_ALPHA_MAX; no colour or class literal in the block", sm, smNote);

  let ta = false, taNote = "";
  if (P && H) {
    const at = (d, ax) => P.row5GummyFrame(bear(ax === "y" ? { gy: 10 + d } : { gx: 10 - d }), CANDY);
    const f0 = at(0), f1 = at(1), f3 = at(3, "y"), f6 = at(6), f9 = at(9);
    const diag = P.row5GummyFrame(bear({ gx: 12, gy: 15 }), CANDY);
    ta = !!f0 && f0.family === "ROUND" && H.m6FamilyOf("gummy") === "ROUND" && f0.primitive === H.shapeRecipe("gummy", {}).primitive && f0.primitive === "bear-cub-block" &&
      f0.verb === "FILL" && f0.twelfths === 0 && f0.arc === 0 && f1.twelfths === 2 && f3.twelfths === 6 && Math.abs(f3.fill - 0.5) < 1e-9 &&
      f6.twelfths === 12 && f9.twelfths === 12 && diag.wander === 5 && diag.twelfths === 10 &&
      f3.filledSegments === H.shapeRecipe("credit", { twelfths: 6 }).filledSegments && Math.abs(f3.arc - Math.PI) < 1e-9 &&
      P.row5GummyFrame({ ...bear({}), kind: "mesa" }, CANDY) === null && P.row5GummyTwelfths({ gx: 1 }) === null;
    taNote = `0->${f0 && f0.twelfths} 1->${f1 && f1.twelfths} 3->${f3 && f3.twelfths} 6->${f6 && f6.twelfths} 9->${f9 && f9.twelfths} (2,5)->${diag && diag.twelfths}`;
  }
  pin("PIN-R5SMTA-2: the Ta leg is shapeRecipe('gummy') -> ROUND (bear-cub-block), verb FILL in the credit resolver's twelfths, keyed to the bear's own wander from home: max(|gx-hx|, |gy-hy|) in twelfths of the 6-cell leash (home 0, 1 cell 2/12, 3 cells 6/12, the leash 12/12, an amble-away past it capped at 12); the filled arc is twelfths/12 of a turn; a non-gummy record draws nothing", ta, taNote);

  const mk = funcBody("row5GummyMark");
  const sync = funcBody("syncGummyMeshes");
  const build = funcBody("buildGummyMesh");
  pin("PIN-R5SMTA-3: the legs are drawn on the bears themselves: syncGummyMeshes calls row5GummyMark(mesh, g) for every live bear in view (after its position and turn), which hangs a flat ring at the bear's feet as a child of the bear's own group -- a faint full ring and a filled arc of the frame's twelfths, both in the frame's SCENT_CLASSES hex at the cap -- rebuilding the arc only when the twelfths change; buildGummyMesh draws the body from the same GUMMY_CANDY_HEX the class reads; a bear leaving view takes its frame with it; readable in play (gummyMark5 hook)",
    !!mk && sync.includes("row5GummyMark(mesh, g);") && sync.indexOf("row5GummyMark(mesh, g);") > sync.indexOf("mesh.rotation.y") &&
      sync.includes("gummyMeshes.delete(id); row5GummyMarks.delete(id);") && build.includes("new THREE.Color(GUMMY_CANDY_HEX)") && !build.includes("0xff8fb3") &&
      mk.includes("row5GummyFrame(g, GUMMY_CANDY_HEX)") && mk.includes("grp.rotation.x = -Math.PI / 2") && mk.includes("mesh.add(grp)") &&
      mk.includes("color: f.hex, transparent: true, opacity: f.alpha * 0.5") && mk.includes("color: f.hex, transparent: true, opacity: f.alpha,") &&
      mk.includes("new THREE.RingGeometry(0.52, 0.66, 48, 1, 0, Math.max(0.0001, f.arc))") && mk.includes("if (mk.tw !== f.twelfths)") &&
      g.includes("gummyMark5: () => [...row5GummyMarks.values()]"));

  pin("PIN-R5SMTA-G (GUARD): row 5's wg9 objects stand as shipped -- spawnGummyBear still writes kind 'gummy' with its home (hx, hy), _gummyTick still refuses a wander step beyond 6 cells from home and still ambles away within 2 blocks of the fox (Ti), the bob Math.sin(now / 520 + g.id) * 0.05 and the interpolated position still drive the mesh, the body's candy still leans 0.35 toward the realm's accent2, the starstuff muffin's S-SWEET pickup pad and its SHRINK stages stand untouched, GUMMY_REALMS are unchanged, and world.js carries no ROW5 code",
    wsrc.includes('id: ++this._gummySeq, kind: "gummy", realmId, gx, gy, pgx: gx, pgy: gy,') && wsrc.includes("hx: gx, hy: gy, spot, alive: true, gentle: true,") &&
      wsrc.includes("if (Math.abs(nx - g.hx) > 6 || Math.abs(ny - g.hy) > 6) continue;") && wsrc.includes("if (dist <= 2) {") &&
      g.includes("Math.sin(now / 520 + g.id) * 0.05") && g.includes("gummyWorldPos(g, monsterRenderAlpha(now))") &&
      g.includes(".lerp(new THREE.Color(paletteFor(g.realmId).accent2), 0.35);") &&
      g.includes('return itemKind === "muffin" ? scentSrEncounter(sr, "S-SWEET") : null;') && g.includes("const Q4_MUFFIN_STAGES") &&
      wsrc.includes('export const GUMMY_REALMS = ["nova", "elven", "orchid", "delta", "willow", "plain"];') && !/ROW5SMTA|row5Gummy/.test(wsrc));

  return { pins };
}
