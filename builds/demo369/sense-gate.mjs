// Runs for Full and Lite. Prior features remain playable without calibration.
import { readFileSync } from "node:fs";
import assert from "node:assert/strict";
import { foxSenses as gate } from "./sense-trials.mjs";
import { SCENT_CLASSES } from "./world.js";

const game = readFileSync(new URL("game3.js", import.meta.url),"utf8");
const ids = Object.keys(gate.features);
const hooks = [...game.matchAll(/\bsignalFoxSense\((\d+),/g)].map(m=>m[1]);
assert.deepEqual(hooks.sort(), ids.sort(), "Each sense effect needs exactly one gameplay hook");
assert.equal(gate.labels.length,6);
assert.equal(new Set(Object.values(gate.features).map(f=>f[1])).size,ids.length);
for (const id of ids) {
  const [name,path] = gate.features[id];
  assert.ok(name && path.startsWith("M"));
  for (const [scentClass,entry] of Object.entries(SCENT_CLASSES)) {
    if (entry.state) continue;
    const event = gate.encode(id,{scentClass,fill:0.5},null,0);
    assert.ok(event && gate.valid(event.cue), "Missing channel on " + name + " / " + scentClass);
  }
}

// Frozen identifiers in demo369 at 454402d. New features use their numeric
// row as the gate key. A separate F-GAME number can map via a tag in its handler.
const legacy = new Set([
  "row35", // Already released upstream in EE 4200 before this PR landed.
  // Re-frozen at the port base, exo 448a64f (NF_SHIP_EE:4517, PORT-PR40):
  // rows already released on exo between 454402d and the port.
  "row13", "row13XFactorFire", "row14", "row28", "row47", "row62", "row62DoorCheckFire",
  "row69", "row69FormFire", "row75", "row75GridFire", "row80", "row80HangFire",
  "F-GAME-105", "F-GAME-110", "F-GAME-111", "F-GAME-112", "F-GAME-113", "F-GAME-114",
  "F-GAME-119", "F-GAME-120", "F-GAME-121", "F-GAME-122", "F-GAME-123", "F-GAME-125",
  "F-GAME-126", "F-GAME-127", "F-GAME-128", "F-GAME-129", "F-GAME-130", "F-GAME-131",
  "F-GAME-132", "F-GAME-133", "F-GAME-134", "F-GAME-135", "F-GAME-136", "F-GAME-138",
  "F-GAME-139", "F-GAME-140", "F-GAME-141", "F-GAME-142", "F-GAME-143", "F-GAME-144",
  "F-GAME-34", "F-GAME-4", "F-GAME-41", "F-GAME-43", "F-GAME-44", "F-GAME-45",
  "F-GAME-5", "F-GAME-51", "F-GAME-52", "F-GAME-54", "F-GAME-55", "F-GAME-56",
  "F-GAME-57", "F-GAME-60", "F-GAME-61", "F-GAME-62", "F-GAME-67", "F-GAME-7",
  "F-GAME-70", "F-GAME-71", "F-GAME-72", "F-GAME-75", "F-GAME-77", "F-GAME-78",
  "F-GAME-79", "F-GAME-83", "F-GAME-84", "F-GAME-85", "F-GAME-86", "F-GAME-87",
  "F-GAME-88", "F-GAME-89", "F-GAME-9", "F-GAME-90", "F-GAME-92", "F-GAME-93",
  "F-GAME-94", "F-GAME-95", "F-GAME-96", "F-GAME-97", "F-GAME-98", "row1",
  "row10", "row100", "row100FoldFire", "row103", "row104", "row106",
  "row106TouchFire", "row109", "row10PortalFire", "row11", "row112", "row112FallFire",
  "row113", "row113CrossFire", "row119", "row119TravelFire", "row11PortraitFire", "row125",
  "row125ThreatFire", "row127", "row127HitFire", "row15", "row17", "row19",
  "row33", "row37", "row43", "row43WashFire", "row45", "row45SwingFire",
  "row49", "row51", "row55", "row56", "row57", "row58",
  "row59", "row60", "row61", "row64", "row7", "row74",
  "row79", "row82", "row83", "row83ChirpFire", "row84", "row85",
  "row85CaptureFire", "row88", "row88StepFire", "row9", "row9GateFire", "row92", "row92SwingFire",
  // Re-frozen at the EE 6137 rebase onto exo 275854b1 (Lumora EE 6132 ruling, option i):
  // Fire functions released on exo after the port base 8e24ec8, before this port lands.
  "row114", "row114TextScaleFire", "row44", "row44SandCueFire",
  "row93", "row93StrikeFire", "row96", "row98", "rowD2",
  "F-GAME-151", /* re-freeze EE 6137 rebase */
  "row46", /* re-freeze EE 6137 rebase */
  "row29", /* re-freeze EE 6137 rebase */
  "row30", /* re-freeze EE 6137 rebase */
  "row32", /* re-freeze EE 6137 rebase */
  "row26", /* re-freeze EE 6137 rebase */
  "F-GAME-149", /* re-freeze EE 6137 rebase */
  "row118", /* re-freeze EE 6565 rebase of PR #98 onto dfea6378: the EE 4761 port predates the sense gate; its sites are row118MeltBlock/row118MeltOpen/row118StepMelt, no *Fire form */
]);
const tags = source => [...source.matchAll(/\bF-GAME-\d+\b|\brow\d+(?=[A-Z])|\browD2(?=[A-Z])/g)].map(m=>m[0]);
const priorMaterials = new Set([1, 2, 5, 7, 9, 10, 11, 13, 18, 23, 24, 26, 27, 28, 29, 30, 31, 35, 37, 45, 46, 47, 49, 51, 53, 54, 55, 56, 57, 58, 59, 61, 63, 66, 67, 68, 70, 72, 74, 75, 77, 79, 82, 83, 85, 89, 90, 92, 95, 96, 97, 98, 99, 100, 101, 102, 103, 104, 106, 107, 109, 110, 113, 114, 115, 116, 117, 118, 119, 120, 121, 122, 123, 125, 126, 161,
  80, 84 /* released on exo before the port base 448a64f */]);
export function verifyCoverage(source) {
  const covered = new Set();
  for (const match of source.matchAll(/function (row(\d+)\w*Fire)\([^)]*\)\s*\{([\s\S]*?)\n\}/g)) {
    const [,name,id,body] = match;
    if (legacy.has(name)) continue;
    assert.ok(ids.includes(id) && body.trimStart().startsWith("if (!signalFoxSense("+id+","),
      name + " must begin with a recognition guard");
    assert.match(body.trimStart().split("\n")[0], /\)\) return;/);
    covered.add("row"+id);
    for (const tag of tags(body)) if (tag.startsWith("F-GAME-")) covered.add(tag);
  }
  for (const tag of new Set(tags(source))) {
    assert.ok(legacy.has(tag) || covered.has(tag), "No guarded event for "+tag);
  }
  for (const [,id] of source.matchAll(/^\s*(\d+):\s*\{\s*fam:\s*"M4/gm)) {
    assert.ok(priorMaterials.has(+id) || covered.has("row"+id), "Ungated M4 row "+id);
  }
}
verifyCoverage(game);

console.log("Sense gate checked " + ids.length + " effects across six channels");
