// FIX-SPAWN (EE 5330): PIN-SC-* -- F-GAME-147 ("way too busy at the
// spawn point", Will, 2026-12-16 21:28 CST). The spawn-crowd pin: at
// spawn, the Arrival calm (Chebyshev ARRIVAL_CALM_CHEB = 7 blocks
// around Nova Prime's Arrival (8,8), DERIVED -- see the DIAGNOSIS)
// holds no standing crowd member. The crowd found on the tree:
// quest givers Claude, Emi, the Bard and Penelope; the Small Sword
// and the Star Lance; the status board; the telling door.
//
// runSpawnCalm(gameUrl) reads ONE tree: its own world.js and
// questgivers.js (imported) and its own game3.js text (the board and
// the door are placed inside the view's build functions). It runs on
// this tree (all must pass) and on the pristine baseline, where every
// leg (1-4) must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

const CALM = 7; // the pin's own copy of the radius (DERIVED, the code's standing Arrival clearing)

export async function runSpawnCalm(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note });
  const W = await import(new URL("./world.js", gameUrl).href);
  const Q = await import(new URL("./questgivers.js", gameUrl).href);
  const g = readFileSync(gameUrl, "utf8");
  const a = W.ARRIVAL.nova;
  const cheb = (x, z) => Math.max(Math.abs(x - a.x), Math.abs(z - a.z));
  const clear = (x, z) => cheb(x, z) > CALM;

  // Where the view builds the board and the door: a literal pair, or
  // (this fix) the world's ARRIVAL_FIXTURES record.
  const fixtureOf = (fn, key) => {
    const i = g.indexOf(`function ${fn}() {`);
    if (i < 0) return null;
    const body = g.slice(i, i + 800);
    const lit = body.match(/const bx = (-?\d+), bz = (-?\d+);/);
    if (lit) return { bx: Number(lit[1]), bz: Number(lit[2]) };
    if (body.includes(`const bx = ARRIVAL_FIXTURES.${key}.bx, bz = ARRIVAL_FIXTURES.${key}.bz;`) && W.ARRIVAL_FIXTURES && W.ARRIVAL_FIXTURES[key])
      return { bx: W.ARRIVAL_FIXTURES[key].bx, bz: W.ARRIVAL_FIXTURES[key].bz };
    return null;
  };
  const board = fixtureOf("buildIntroScreen", "statusBoard");
  const door = fixtureOf("buildTellingDoor", "tellingDoor");
  const novaGivers = Q.QUEST_GIVERS.filter((q) => q.realm === "nova");
  const giver = (id) => novaGivers.find((q) => q.id === id);
  const novaItems = Object.entries(W.ITEM_SPOTS).filter(([, s]) => s.realmId === "nova" && s.y === undefined);
  const fmt = (n, x, z) => `${n}(${x},${z}) cheb ${cheb(x, z)}`;

  pin("PIN-SC-1: no Nova Prime quest giver stands inside the Arrival calm (Chebyshev > 7 from (8,8)) -- Claude, Emi, the Bard and Penelope moved out",
    novaGivers.length > 0 && novaGivers.every((q) => clear(q.bx, q.bz)),
    novaGivers.filter((q) => !clear(q.bx, q.bz)).map((q) => fmt(q.id, q.bx, q.bz)).join("; "));
  pin("PIN-SC-2: no Nova Prime surface pickup stands inside the Arrival calm -- the Small Sword and the Star Lance moved out",
    novaItems.length > 0 && novaItems.every(([, s]) => clear(s.bx, s.bz)),
    novaItems.filter(([, s]) => !clear(s.bx, s.bz)).map(([k, s]) => fmt(k, s.bx, s.bz)).join("; "));
  pin("PIN-SC-3: neither Arrival fixture -- the status board, the telling door -- stands inside the Arrival calm",
    !!board && !!door && clear(board.bx, board.bz) && clear(door.bx, door.bz),
    `board ${board ? fmt("", board.bx, board.bz) : "unresolved"}; door ${door ? fmt("", door.bx, door.bz) : "unresolved"}`);
  pin("PIN-SC-4: the calm is the world's own law -- world.js exports ARRIVAL_CALM_CHEB = 7 and arrivalCalmClear, which refuses the Arrival pad's old crowd cells and clears every moved member",
    W.ARRIVAL_CALM_CHEB === CALM && typeof W.arrivalCalmClear === "function" &&
      !W.arrivalCalmClear("nova", 4, 8) && !W.arrivalCalmClear("nova", 13, 10) && !W.arrivalCalmClear("nova", 15, 12) &&
      novaGivers.every((q) => W.arrivalCalmClear("nova", q.bx, q.bz)) &&
      novaItems.every(([, s]) => W.arrivalCalmClear("nova", s.bx, s.bz)) &&
      !!board && !!door && W.arrivalCalmClear("nova", board.bx, board.bz) && W.arrivalCalmClear("nova", door.bx, door.bz));

  // GUARD: baseline-invariant shipped code only. The crowd moved, it
  // did not vanish; the Arrival beat is untouched.
  pin("PIN-SC-G (GUARD): the crowd still stands in Nova Prime and the Arrival beat is unchanged -- Claude, Emi, the Bard and Penelope are Nova Prime givers, the Bard on the telling door's own cell; the Small Sword and Star Lance are Nova Prime items; the view still builds the status board and the telling door; the fox still spawns at ARRIVAL.nova (8,8); the shaft mouth stays (44,30) and the worn path still runs Arrival -> shaft",
    ["claude", "emi", "the-bard", "penelope"].every((id) => !!giver(id)) &&
      !!door && giver("the-bard").bx === door.bx && giver("the-bard").bz === door.bz &&
      !!W.ITEM_SPOTS.sword && W.ITEM_SPOTS.sword.realmId === "nova" && !!W.ITEM_SPOTS.lance && W.ITEM_SPOTS.lance.realmId === "nova" &&
      !!board && g.includes("function buildIntroScreen() {") && g.includes("function buildTellingDoor() {") &&
      a.x === 8 && a.z === 8 &&
      g.includes('state.pos.set(ARRIVAL.nova.x + 0.5, heightAt("nova", ARRIVAL.nova.x, ARRIVAL.nova.z) + 1.01, ARRIVAL.nova.z + 0.5);') &&
      W.DUNGEON.shaftX === 44 && W.DUNGEON.shaftZ === 30 &&
      typeof W.hallPathWear === "function" && W.hallPathWear(8, 8) && W.hallPathWear(30, 22));

  return { pins };
}

// The named re-pin helper (the stripTell / restoreRoster idiom): the
// standing world.js byte/sha guards read world.js through this, which
// removes the marked SPAWN-CALM block and puts the two moved item
// spots back as they were. Nothing else is touched; a text without
// the marks passes through unchanged.
export const SPAWN_CALM_RESTORE = [
  ['  sword: { realmId: "nova", bx: 17, bz: 15 }, // FIX-SPAWN (EE 5330): was (11,10), inside the Arrival calm; now on the worn path toward the shaft\n',
    '  sword: { realmId: "nova", bx: 11, bz: 10 },\n'],
  ['  lance: { realmId: "nova", bx: 20, bz: 17 }, // FIX-SPAWN (EE 5330): was (15,12), inside the Arrival calm; further along the same path\n',
    '  lance: { realmId: "nova", bx: 15, bz: 12 },\n'],
];
export function restoreSpawnCalm(t) {
  if (typeof t !== "string") return t;
  const i = t.indexOf("// SPAWN-CALM-BEGIN\n"), e = "// SPAWN-CALM-END\n", j = t.indexOf(e);
  let out = (i < 0 || j < i) ? t : t.slice(0, i) + t.slice(j + e.length + 1);
  for (const [now, was] of SPAWN_CALM_RESTORE) out = out.split(now).join(was);
  return out;
}
