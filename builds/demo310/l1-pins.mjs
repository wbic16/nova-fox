// l1-pins.mjs — PIN-L1-* (L1 Sun-True Faces, EE 2826). Pure checks against a build tree's game3.js + world.js.
//   runL1(treeUrl) -> { a, b, c, d, rows, maxDeltaNova, mesherKind }   (raw falsifier truth values)
//   node l1-pins.mjs <treeDir>      prints the truth table (used for the fail-on-baseline run against pristine demo300)
// Falsifiers, exactly as pre-registered:
//   (a) for every realm, the computed shade of the face whose normal best matches the realm sun azimuth exceeds the opposite face's shade;
//   (b) Nova Prime's six computed shades equal the legacy table within +/-0.02 — FAILED honestly at the
//       producer (max|delta| 0.562); RE-BASED at ship time per the EE 2832 ruling to the sun-true
//       table (bSunTrue / maxDeltaSunTrue below). The legacy computation is kept for the record.
//   (c) all computed shades within [0.35, 1.0];
//   (d) the pristine demo300 baseline fails (a) for at least one non-Prime realm (evaluated on the legacy table).
import { readFileSync } from "node:fs";
import { pathToFileURL, fileURLToPath } from "node:url";

const NORMALS = [[1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1]];
const LEGACY = [0.82, 0.82, 1.0, 0.62, 0.7, 0.7];
const SUNTRUE_NOVA = [0.35, 0.35, 0.438, 0.35, 0.35, 0.895]; // EE 2832: the accepted sun-true Nova shades

export async function runL1(treeUrl) {
  const base = new URL("./", treeUrl);
  const world = await import(new URL("./world.js", base).href);
  const game = readFileSync(new URL("./game3.js", base), "utf8");
  const legacyM = game.match(/const FACE_SHADE = \[([^\]]+)\]/);
  const legacy = legacyM ? legacyM[1].split(",").map(Number) : null;
  // The tree's mesher: if it defines sunTrueFaceShades, use that function (extracted from source, run in isolation);
  // if not (the pristine tree), the mesher's effective shade for EVERY realm is the legacy table.
  let shadesFor, mesherKind;
  const fm = game.match(/function sunTrueFaceShades\(sunPosition\) \{[\s\S]*?\n\}\n/);
  const consts = game.match(/const SUNTRUE_FLOOR = [^;]+;/);
  const fn = fm && consts ? new Function("FACES", `${consts[0]}\n${fm[0]}\nreturn sunTrueFaceShades;`)(NORMALS.map((dir) => ({ dir }))) : null;
  if (fn) { mesherKind = "sun-true"; shadesFor = (realm) => fn(world.sunDirFor(realm).position).shade; }
  else { mesherKind = "legacy-table"; shadesFor = () => legacy; }
  const realms = [...world.REALMS.map((r) => r.id), "blade-guide", "jenny-codex"];
  const rows = [];
  let a = true, c = true;
  const sideFaces = [0, 1, 4, 5];
  for (const id of realms) {
    const s = world.sunDirFor(id), sh = shadesFor(id);
    const az = s.azimuthDeg * Math.PI / 180, h = [Math.cos(az), Math.sin(az)];
    let best = sideFaces[0], bd = -Infinity;
    for (const f of sideFaces) { const d = NORMALS[f][0] * h[0] + NORMALS[f][2] * h[1]; if (d > bd) { bd = d; best = f; } }
    const opp = best ^ 1;
    const ok = sh[best] > sh[opp];
    if (!ok) a = false;
    if (!sh.every((v) => v >= 0.35 - 1e-9 && v <= 1.0 + 1e-9)) c = false;
    rows.push({ id, az: s.azimuthDeg, best, opp, shadeBest: sh[best], shadeOpp: sh[opp], aOk: ok });
  }
  const nova = shadesFor("nova");
  const maxDeltaNova = Math.max(...nova.map((v, i) => Math.abs(v - LEGACY[i])));
  const b = maxDeltaNova <= 0.02 + 1e-9;
  const maxDeltaSunTrue = Math.max(...nova.map((v, i) => Math.abs(v - SUNTRUE_NOVA[i])));
  const bSunTrue = maxDeltaSunTrue <= 0.02 + 1e-9;
  // (d): the legacy table, taken as the pristine baseline's shades, fails (a) for >=1 non-Prime realm
  let d = false;
  for (const id of realms) {
    if (id === "nova") continue;
    const s = world.sunDirFor(id), az = s.azimuthDeg * Math.PI / 180, h = [Math.cos(az), Math.sin(az)];
    let best = sideFaces[0], bd = -Infinity;
    for (const f of sideFaces) { const dd = NORMALS[f][0] * h[0] + NORMALS[f][2] * h[1]; if (dd > bd) { bd = dd; best = f; } }
    if (!(LEGACY[best] > LEGACY[best ^ 1])) { d = true; break; }
  }
  return { a, b, c, d, rows, maxDeltaNova, maxDeltaSunTrue, bSunTrue, novaShades: nova, mesherKind, legacyInSource: legacy };
}

if (process.argv[1] && fileURLToPath(import.meta.url) === process.argv[1]) {
  const dir = process.argv[2] || ".";
  const r = await runL1(pathToFileURL(new URL(dir.endsWith("/") ? dir : dir + "/", pathToFileURL(process.cwd() + "/")).pathname + "x"));
  console.log(`tree ${dir} — mesher: ${r.mesherKind}`);
  console.log(`(a) every realm best>opposite : ${r.a ? "HOLDS" : "FAILS"}  (${r.rows.filter((x) => !x.aOk).length}/${r.rows.length} realms fail)`);
  console.log(`(b) Nova == legacy within 0.02: ${r.b ? "HOLDS" : "FAILS"}  (max |delta| = ${r.maxDeltaNova.toFixed(3)})`);
  console.log(`(c) all shades in [0.35,1.0]  : ${r.c ? "HOLDS" : "FAILS"}`);
  console.log(`(d) legacy table fails (a) for >=1 non-Prime realm: ${r.d ? "TRUE" : "FALSE"}`);
}
