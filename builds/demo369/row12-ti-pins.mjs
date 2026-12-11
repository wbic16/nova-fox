// ROW 12 Ti (EE 4056, port of the EE 3272 producer delta) — PIN-R12TI-1..7. Run standalone: node row12-ti-pins.mjs [treeDir]. Also inside test3.mjs.
// How the beat LOOKS in play is HUMAN-EYES / MCP-play evidence; nothing here claims it.
// Deviations from the EE 3272 pins, named in DIAGNOSIS-ROW-12-TI-ee4056.md:
//  (a) PIN-R12TI-6 restated as a GUARD in self-containment form (the EE 3272 guard compared
//      world.js byte-for-byte against demo345; demo369's world.js differs from demo368's by
//      demo369's own shipped delta, so a byte comparison would fail on shipped work, not on
//      this item — same adaptation class as Row 2's PIN-R2SM-4 at EE 4053).
//  (b) PIN-R12TI-7 (GUARD) added: re-verifies row 12's other five legs at their demo369 sites.
//  (c) The standalone baseline default is demo368 (demo369's immediate predecessor), not demo345.
import { readFileSync } from "node:fs";
import { fileURLToPath, pathToFileURL } from "node:url";
const between = (src, a, b) => { const i = src.indexOf(a), j = src.indexOf(b, i + 1); return i >= 0 && j > i ? src.slice(i, j) : ""; };

export async function row12TiPins(check, treeUrl, baselineUrl) {
  const C = await import(new URL("./collectibles.js", treeUrl).href);
  const game = readFileSync(new URL("./game3.js", treeUrl), "utf8");
  const safe = (fn) => { try { return !!fn(); } catch (e) { return false; } };
  const q = C.COLLECT_BEAT_MS / 4;

  check("PIN-R12TI-1 (the beat is live and stepped): a landed character's emissive differs across the four held steps of one period, holds flat inside a step, and repeats a period later",
    safe(() => {
      const v = [0, 1, 2, 3].map((k) => C.collectEncounterBeat(100, 100, k * q + 10).emissive);
      if (new Set(v).size < 3) return false;
      if (C.collectEncounterBeat(100, 100, 10).emissive !== C.collectEncounterBeat(100, 100, q - 10).emissive) return false;
      return C.collectEncounterBeat(100, 100, 10 + C.COLLECT_BEAT_MS).emissive === v[0];
    }));
  check("PIN-R12TI-2 (the record renews itself): each whole EE since the grant strikes one mark (cap 5) and lifts the beat's floor; the same instant at a later EE reads higher until the cap",
    safe(() => {
      const at = (ee) => C.collectEncounterBeat(100, ee, 10);
      if (at(100).marks !== 0 || at(103).marks !== 3 || at(500).marks !== C.COLLECT_BEAT_MARKS_MAX) return false;
      return at(101).emissive > at(100).emissive && at(103).emissive > at(101).emissive && at(500).emissive === at(105).emissive && at(99).marks === 0;
    }));
  check("PIN-R12TI-3 (unmet figures carry no beat): no grant (null/undefined/non-number) returns null — the beat starts only at a landed meeting",
    safe(() => C.collectEncounterBeat(undefined, 100, 5) === null && C.collectEncounterBeat(null, 100, 5) === null && C.collectEncounterBeat("x", 100, 5) === null && C.collectBeatMarks(null, 5) === 0 && C.COLLECT_BEAT_BASE === 0.3));
  check("PIN-R12TI-4 (it runs where the player looks, not at the meeting): the beat is written from syncCollectMeshes' per-frame loop from collectState.grants + epochEE + the clock, onto the figure's own material; collectMeet (the one-frame So/To event) never touches it",
    safe(() => {
      const sync = between(game, "function syncCollectMeshes()", "// The surfaces (design section 3)");
      const meet = between(game, "function collectMeet(entry)", "// The approach trigger");
      return /collectEncounterBeat\(collectState\.grants\[p\.id\], epochEE\(\), performance\.now\(\)\)/.test(sync)
        && /beatMat\.emissiveIntensity = bt\.emissive/.test(sync) && !/collectEncounterBeat|beatMat/.test(meet)
        && /grp\.userData\.beatMat = mat;/.test(between(game, "function buildCollectMesh(entry)", "function syncCollectMeshes()"));
    }));
  check("PIN-R12TI-5 (colour must not lie, no sixth shape verb): the beat writes emissive INTENSITY only — no colour, scale, geometry or rotation write in its lines, and the pure terms carry no hue",
    safe(() => {
      const sync = between(game, "function syncCollectMeshes()", "// The surfaces (design section 3)");
      const lines = sync.split("\n").filter((l) => /collectEncounterBeat|beatMat/.test(l)).join("\n");
      const src = readFileSync(new URL("./collectibles.js", treeUrl), "utf8");
      const pure = between(src, "export function collectEncounterBeat", "// ---------- the surfaces");
      return lines.length > 0 && !/\.(scale|color|rotation|geometry)/.test(lines.replace(/emissiveIntensity/g, "")) && !/color|scale|hue/i.test(pure)
        && Object.keys(C.collectEncounterBeat(1, 2, 3)).sort().join() === "emissive,marks,step";
    }));
  check("PIN-R12TI-6 (GUARD, self-containment): world.js carries no beat reference on this tree or the baseline tree, and the unmet figure's emissive base still reads 0.3 in buildCollectMesh",
    safe(() => {
      const w = readFileSync(new URL("./world.js", treeUrl), "utf8");
      if (/collectEncounterBeat|beatMat/.test(w)) return false;
      if (baselineUrl) { const wb = readFileSync(new URL("./world.js", baselineUrl), "utf8"); if (/collectEncounterBeat|beatMat/.test(wb)) return false; }
      return /emissiveIntensity: 0\.3 \}\);/.test(between(game, "function buildCollectMesh(entry)", "function syncCollectMeshes()"));
    }));
  check("PIN-R12TI-7 (GUARD, row 12's other five legs stand): Si buildCollectMesh/syncCollectMeshes figures in-realm; So collectMeet sfx.chime(); To collectMeet sfx.impactSound(\"M8\", \"A7\", 0.5); Sm collectMeet coinFloater scentSurfaceClass(\"collectible\") + candLegsSm(12); Ta buildCollectMesh shapeRecipe(\"collect\", entry.id)",
    safe(() => {
      const meet = between(game, "function collectMeet(entry)", "// The approach trigger");
      const build = between(game, "function buildCollectMesh(entry)", "function syncCollectMeshes()");
      return /function syncCollectMeshes\(\)/.test(game)
        && /sfx\.chime\(\)/.test(meet)
        && /sfx\.impactSound\("M8", "A7", 0\.5\)/.test(meet)
        && /coinFloater\(meetFloater, scentSurfaceClass\("collectible"\)\)/.test(meet)
        && /candLegsSm\(12, scentSurfaceClass\("collectible"\)\)/.test(meet)
        && /shapeRecipe\("collect", entry\.id\)/.test(build);
    }));
}
if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const dir = pathToFileURL((process.argv[2] ? process.argv[2].replace(/\/?$/, "/") : fileURLToPath(new URL("./", import.meta.url))));
  let fail = 0; await row12TiPins((n, ok) => { console.log((ok ? "PASS " : "FAIL ") + n.slice(0, 90)); if (!ok) fail++; }, dir, new URL("../demo368/", dir));
  process.exit(fail ? 1 : 0);
}
