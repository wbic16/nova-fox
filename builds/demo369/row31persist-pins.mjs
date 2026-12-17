// ROW-31 Ta (FIX-63, EE 4883): the Hardcore golden frame's SPLIT survives
// a reload. Row 31's taste->shape leg (EE 4024, 410fa17) split the golden
// viewport's top bar on a Hardcore burn — but the frame lived only in the
// session (lastHardcoreDeathShape = null at boot). After a reload the
// golden pane still held the death (identity.deathMoment persists) while
// its frame drew WHOLE over a burn that stood: the shape lied. The fix
// persists the latest death's plan beside its moment (identity.js
// deathPlan, set by applyDeath, kept by loadIdentityState) and boot reads
// the frame back through the same resolver (game3.js
// row31ShapeFromIdentity -> m6HardcoreShapeFrame).
//
// runRow31Persist(gameUrl) EXECUTES both halves on one tree: the tree's
// identity.js (imported) and the tree's ROW31 block (extracted from its
// game3.js with the Q4/M6 shape code it calls). PIN-R31P-1..3 pass here
// and FAIL by name on demo368 (no deathPlan, no boot read); the guard
// PIN-R31P-G (the in-session SPLIT/whole frame and applyDeath's plan)
// passes on both.
import { readFileSync } from "node:fs";

export async function runRow31Persist(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const I = await import(new URL("./identity.js", gameUrl).href);

  // The tree's shape code: shapeRecipe + the M6 ward (both trees), and
  // the ROW31 block (this tree; demo368 predates it — Row 31's own pins
  // use demo363 as their pre-item tree).
  let S = null, W6 = null, bootErr = "";
  try {
    const a = g.indexOf("const Q4_MUFFIN_SCALE"), m = g.indexOf("// The family motif (1a's hook");
    const fn = (sig) => { const i = g.indexOf(sig); if (i < 0) return ""; const j = g.indexOf("\n}", i); return j > i ? g.slice(i, j + 2) : ""; };
    const wardConsts = (g.match(/^const M6_WARD_[A-Z_]+ = [^;]+;/gm) || []).join("\n");
    W6 = new Function("SENSE_VOCAB", g.slice(a, m) + "\n" + wardConsts + "\n" + fn("function m6WardSplitOf(") + "\n" + fn("function m6WardTopProfile(") + "\n;return { shapeRecipe };")(globalThis.SENSE_VOCAB);
  } catch (e) { W6 = null; }
  try {
    const a = g.indexOf("const Q4_MUFFIN_SCALE"), b = g.indexOf("// ROW31-END");
    if (a < 0 || b < a) throw new Error("no ROW31 block in this tree");
    const wants = ["m6HardcoreShapeFrame"];
    if (g.slice(a, b).includes("function row31ShapeFromIdentity(")) wants.push("row31ShapeFromIdentity");
    S = new Function("SENSE_VOCAB", "NF_TUNING", "NF_REALMS", g.slice(a, b) + "\n;return { " + wants.join(", ") + " };")(globalThis.SENSE_VOCAB, globalThis.NF_TUNING, globalThis.NF_REALMS);
  } catch (e) { bootErr = String(e && e.message || e); }

  // A Hardcore fox with a chosen home, dying three ways.
  const fox = () => {
    const st = I.newIdentityState();
    st.id = "$fox"; st.n = 2; st.ee = 4883;
    st.coord = [3, 1, 4, 1, 5, 9, 2, 6, 5]; st.home = [7, 7, 7, 1, 1, 1, 2, 2, 2]; st.homeChosen = true;
    st.hardcoreUnlocked = true;
    return st;
  };
  const reload = (st) => I.loadIdentityState(JSON.parse(JSON.stringify(st)));
  const runs = {};
  try {
    const burnt = fox(); I.setHardcore(burnt, true);
    runs.burnPlan = I.applyDeath(burnt, "ashfall", 1, 2, 3, 1795327200000, new Map());
    runs.burnt = burnt;
    const kept = fox(); I.setHardcore(kept, true); kept.homeChosen = false; kept.home = null;
    runs.keptPlan = I.applyDeath(kept, "logos", 0, 0, 0, 1795327200000, new Map());
    runs.kept = kept;
    const normal = fox();
    runs.normalPlan = I.applyDeath(normal, "nova", 0, 0, 0, 1795327200000, new Map());
    runs.normal = normal;
  } catch (e) { bootErr = bootErr || String(e && e.message || e); }

  // 1. the record: applyDeath keeps the plan with the moment; a reload keeps it.
  let rec = false, recNote = bootErr;
  try {
    const b = runs.burnt, k = runs.kept, n = runs.normal;
    const set = b && b.deathPlan && b.deathPlan.hardcore === true && b.deathPlan.burned === runs.burnPlan.burned && runs.burnPlan.burned === true &&
      k.deathPlan && k.deathPlan.hardcore === true && k.deathPlan.burned === false &&
      n.deathPlan && n.deathPlan.hardcore === false && n.deathPlan.burned === false;
    const rb = reload(b), rk = reload(k), rn = reload(n);
    const kept = JSON.stringify(rb.deathPlan) === JSON.stringify({ hardcore: true, burned: true }) &&
      JSON.stringify(rk.deathPlan) === JSON.stringify({ hardcore: true, burned: false }) &&
      JSON.stringify(rn.deathPlan) === JSON.stringify({ hardcore: false, burned: false });
    const junk = I.loadIdentityState({ ...JSON.parse(JSON.stringify(b)), deathPlan: { hardcore: "yes", burned: 1 } }).deathPlan === null &&
      I.loadIdentityState({ ...JSON.parse(JSON.stringify(b)), deathMoment: null }).deathPlan === null &&
      JSON.stringify(I.loadIdentityState({ ...JSON.parse(JSON.stringify(b)), deathPlan: { hardcore: false, burned: true } }).deathPlan) === JSON.stringify({ hardcore: false, burned: false }) &&
      I.newIdentityState().deathPlan === null && I.loadIdentityState(null).deathPlan === null;
    rec = set && kept && junk;
    recNote = `set=${set} reloadKept=${kept} junkRefused=${junk}`;
  } catch (e) { recNote = String(e && e.message || e); }
  pin("PIN-R31P-1: the death plan is part of the identity record — applyDeath keeps { hardcore, burned } beside the death moment (a burned Hardcore death, an unburned Hardcore rescue, a normal death), a reload (JSON round trip through loadIdentityState) keeps it exactly, and a malformed plan, a plan without a moment, or a burn without Hardcore never loads as a burn", rec, recNote);

  // 2. boot reads the same frame back: SPLIT after a burn, whole after an
  // unburned rescue, nothing after a normal death or none.
  let boot = false, bootNote = bootErr;
  try {
    const F = S && S.row31ShapeFromIdentity;
    if (typeof F !== "function") throw new Error("no row31ShapeFromIdentity in the ROW31 block");
    const live = (plan, hc) => S.m6HardcoreShapeFrame({ hardcore: hc, burned: plan.burned, rescue: plan.rescue }); // identityOnDeath's own call
    const fb = F(reload(runs.burnt)), fk = F(reload(runs.kept)), fn = F(reload(runs.normal)), f0 = F(I.newIdentityState());
    const sameB = JSON.stringify(fb) === JSON.stringify(live(runs.burnPlan, true));
    const sameK = JSON.stringify(fk) === JSON.stringify(live(runs.keptPlan, true));
    boot = !!fb && fb.verb === "SPLIT" && fb.splitGap > 0 && fb.family === "ANGULAR" && sameB &&
      !!fk && fk.verb === null && fk.splitGap === 0 && sameK && fn === null && f0 === null && F(null) === null;
    bootNote = `burnt=${fb && fb.verb} kept=${fk && String(fk.verb)} normal=${fn} fresh=${f0} sameAsDeath=${sameB && sameK}`;
  } catch (e) { bootNote = String(e && e.message || e); }
  pin("PIN-R31P-2: after a reload the golden frame is the frame the death left — row31ShapeFromIdentity on the reloaded record gives the SPLIT (ANGULAR ward, gap open) after a Hardcore burn and the whole frame after an unburned rescue, each deep-equal to the frame identityOnDeath computed at the death; nothing after a normal death or for a fox who has not died", boot, bootNote);

  // 3. wired: boot seeds the frame the viewports and the death record read.
  const at = g.indexOf("const identity = loadIdentityState(LS.get(\"nova-phox-identity\", null));");
  const seed = g.indexOf("let lastHardcoreDeathShape = row31ShapeFromIdentity(identity);");
  const wired = at >= 0 && seed > at &&
    g.includes("const hs31 = vp.golden ? lastHardcoreDeathShape : null;") &&
    g.includes("hardcoreShape: lastHardcoreDeathShape };") &&
    g.includes("lastHardcoreDeathShape = m6HardcoreShapeFrame({ hardcore: !!identity.hardcore, burned: plan.burned, rescue: plan.rescue });");
  pin("PIN-R31P-3: boot seeds lastHardcoreDeathShape from the loaded identity (after the identity loads), the same variable syncViewports splits the golden pane's top bar from and the death record ('the golden frame stands split…') reads — and the in-session death still sets it from the death's own plan", wired);

  // G. guard (both trees): the in-session leg and applyDeath's plan stand.
  let guard = false, guardNote = bootErr;
  try {
    const sp = W6.shapeRecipe("ward", { wardCharge: 0 }), wh = W6.shapeRecipe("ward", { wardCharge: 1 });
    guard = sp.split === "split" && sp.family === "ANGULAR" && wh.split !== "split" &&
      runs.burnPlan.burned === true && runs.burnPlan.rescue === true && runs.keptPlan.burned === false && runs.keptPlan.rescue === true &&
      runs.normalPlan.burned === false && runs.normalPlan.rescue === false && runs.normal.deathMoment.realm === "nova";
    guardNote = `ward0=${sp.split} ward1=${wh.split} plans=${JSON.stringify([runs.burnPlan, runs.keptPlan, runs.normalPlan])}`;
  } catch (e) { guardNote = String(e && e.message || e); }
  pin("PIN-R31P-G (GUARD): what the frame is built from stands on both trees — GROK-1C's ward (ANGULAR) is SPLIT at charge 0 and whole at charge 1 (the resolver m6HardcoreShapeFrame routes through), and applyDeath's returned plan ({burned, rescue}: a Hardcore burn, an unburned rescue, a normal death) and the captured moment are unchanged", guard, guardNote);
  return { pins };
}
