#!/usr/bin/env python3
# demo34 (EE 1034 batch) test3.mjs: imports for the new machinery,
# the EE 1023 warp pin rewritten to the new truth, and the EE 1034
# pin sections (tunnels, monsters, flight gate, item purpose).
import sys

def rep(src, old, new, n=1):
    c = src.count(old)
    assert c == n, f"anchor count {c} != {n} for: {old[:70]!r}"
    return src.replace(old, new)

PINS = r'''
// --- EE 1034: wormhole tunnels — records, resolver, geometry --------------
{
  const endA = { realmId: "nova", mx: 20, mz: 8, dx: 1, dz: 0, floorY: 12, gdir: 1 };
  const endB = { realmId: "ashfall", mx: 30, mz: 40, dx: 0, dz: -1, floorY: 9, gdir: 1 };
  const t1 = makeTunnel("fox-one", endA, endB, 1000);
  const parsed = parseTunnelScroll(tunnelLine(t1));
  check("a craft line parses back to its tunnel",
    parsed.length === 1 && parsed[0].kind === "craft" &&
    parsed[0].crafter === "fox-one" && parsed[0].a.mx === 20 &&
    parsed[0].b.realmId === "ashfall" && parsed[0].ts === 1000);
  const t2 = makeTunnel("fox-one", { ...endA, mx: 44 }, endB, 2000);
  const t3 = makeTunnel("fox-two", endA, endB, 1500);
  const records = [...parseTunnelScroll(tunnelLine(t1)),
                   ...parseTunnelScroll(tunnelLine(t3)),
                   ...parseTunnelScroll(tunnelLine(t2))];
  const standing = resolveTunnels(records);
  check("craft A->B twice: only the second stands for that crafter",
    standing.filter((t) => t.crafter === "fox-one").length === 1 &&
    standing.find((t) => t.crafter === "fox-one").a.mx === 44);
  check("another crafter's A->B stands alongside",
    standing.some((t) => t.crafter === "fox-two" && t.a.mx === 20));
  const retired = resolveTunnels([...records,
    ...parseTunnelScroll(tunnelRetireLine("fox-one", "nova", "ashfall", 3000))]);
  check("a retirement record removes only the crafter's own tunnel",
    retired.filter((t) => t.crafter === "fox-one").length === 0 &&
    retired.some((t) => t.crafter === "fox-two"));
  check("a standing tunnel serves a link whose mouth is at its mouth",
    tunnelServes(standing, "nova", "ashfall", 21, 8) === standing.find((t) => t.crafter === "fox-two"));
  check("no tunnel serves a mouth far from every standing mouth",
    tunnelServes(standing, "nova", "ashfall", 90, 90) === null);

  // The bore in generation: real blocks, the home realm's lining.
  const s = new Subspace();
  s.getScroll("nova", 1, 0);
  const changed = s.applyTunnels([t1]);
  check("applyTunnels reports the new bore", changed.includes(tunnelKey(t1)));
  check("applying the same standing set again changes nothing",
    s.applyTunnels([t1]).length === 0);
  const chunk = genChunk(s, "nova", 1, 0);
  const at = (x, y, z) => chunkBlock(chunk, x - 16, y, z);
  check("the bore's floor is lining, at the mouth's ground",
    at(22, 12, 8) === BLOCK.STONE);
  check("the bore's interior is air the fox walks",
    at(22, 13, 8) === BLOCK.AIR && at(22, 14, 8) === BLOCK.AIR);
  check("the bore's wall stands at its side", at(22, 13, 10) === BLOCK.STONE);
  check("a crystal course rings the bore every five blocks",
    at(25, 13, 10) === BLOCK.CRYSTAL);
  check("past the bore's end the world is its own again",
    tunnelBlockAt(t1, "nova", 20 + TUNNEL_LEN + 2, 13, 8) === null);
  // Permanence: build -> record -> reload equivalence.
  const scrollText = s.tunnels.map(tunnelLine).join("\n");
  const s2 = new Subspace();
  s2.getScroll("nova", 1, 0);
  s2.applyTunnels(resolveTunnels(parseTunnelScroll(scrollText)));
  check("build -> record -> reload: the same tunnel stands",
    s2.tunnels.length === 1 && tunnelKey(s2.tunnels[0]) === tunnelKey(t1));
  const prog = tunnelProgress(t1, "nova", 20 + TUNNEL_LEN - 2, 8);
  check("progress reads the walk: far along, on the line",
    !!prog && prog.along === TUNNEL_LEN - 2 && prog.lat === 0);
  // Inverted: the bore hangs from the vault (surface course at
  // floorY + 1 — feet rest at feetY + 1 on either surface).
  const tInv = makeTunnel("fox-one",
    { realmId: "nova", mx: 20, mz: 8, dx: 1, dz: 0, floorY: 30, gdir: -1 }, endB, 5000);
  check("an inverted bore's surface course rides the vault",
    tunnelBlockAt(tInv, "nova", 22, 31, 8) === BLOCK.STONE);
  check("an inverted bore's interior opens away from the vault",
    tunnelBlockAt(tInv, "nova", 22, 30, 8) === BLOCK.AIR &&
    tunnelBlockAt(tInv, "nova", 22, 29, 8) === BLOCK.AIR);
}

// --- EE 1034: monsters with intent -----------------------------------------
{
  const s = new Subspace();
  s.getScroll("nova", 0, 0);
  s.monsters.length = 0;
  const m = s.spawnMonster("nova", 12, 12, "surface");
  const pal = s.spawnMonster("nova", 15, 12, "surface");
  check("EE 1034: a surface thing has hp 2", m.hp === 2);
  check("the first strike wounds, wakes it, and calls the pack",
    s.strikeMonster(m) === false && m.alive && m.engaged === true &&
    pal.aggro === true);
  check("the second strike kills", s.strikeMonster(m) === true && !m.alive);

  // Roles: some surface things rise as stalkers.
  const sR = new Subspace();
  sR.getScroll("nova", 0, 0); sR.getScroll("nova", 1, 0);
  sR.monsters.length = 0;
  let stalker = null, hunter = null;
  for (let i = 0; i < 24 && !(stalker && hunter); i++) {
    const c = sR.spawnMonster("nova", 4 + (i % 12), 4 + Math.floor(i / 12), "surface");
    if (c.role === "stalker" && !stalker) stalker = c;
    if (c.role !== "stalker" && !hunter) hunter = c;
  }
  check("some surface things rise as stalkers", !!stalker && !!hunter);
  // A stalker beyond 6 cells closes one step more than a hunter.
  const place = (c, gx, gy) => { c.gx = gx; c.gy = gy; c.hx = gx; c.hy = gy; c.aggro = false; c.engaged = false; };
  place(stalker, 14, 10); place(hunter, 14, 14);
  sR.monsters = [stalker, hunter];
  sR.tick({ realmId: "nova", bx: 49, bz: 29 }); // the fox at cell (24, 14)... stalker's row first
  check("a stalker beyond reach closes two cells at a step",
    stalker.gx === 16, `gx=${stalker.gx}`);
  const sH = new Subspace();
  sH.getScroll("nova", 0, 0); sH.getScroll("nova", 1, 0);
  sH.monsters.length = 0;
  const h2 = sH.spawnMonster("nova", 14, 14, "surface");
  h2.role = "hunter"; h2.aggro = false; h2.engaged = false;
  sH.tick({ realmId: "nova", bx: 49, bz: 29 });
  check("a hunter at the same distance closes one",
    h2.gx === 15, `gx=${h2.gx}`);

  // Intercept: an aggroed thing runs to where the fox is GOING —
  // it overshoots the fox's current cell toward his next one.
  const mk = (lastCell) => {
    const sx = new Subspace();
    sx.getScroll("nova", 0, 0); sx.getScroll("nova", 1, 0);
    sx.monsters.length = 0;
    const h = sx.spawnMonster("nova", 20, 10, "surface");
    h.aggro = true; h.aggroTicks = 9999;
    sx._playerCell = { x: lastCell, y: 10 };
    sx.tick({ realmId: "nova", bx: 43, bz: 21 }); // the fox at cell (21, 10)
    return h.gx;
  };
  check("a running fox is intercepted: the hunter overshoots his cell",
    mk(19) === 22, `gx=${mk(19)}`);
  check("a standing fox is simply reached",
    mk(21) === 21, `gx=${mk(21)}`);
}

// --- EE 1034: the flight gate ------------------------------------------------
{
  const free = newEconomyState();
  const paid = newEconomyState();
  paid.entitlement.status = "paid";
  check("flight: a free fox is refused", flightUnlocked(free, false).ok === false);
  check("flight: a paid fox flies, via paid", flightUnlocked(paid, false).via === "paid");
  check("flight: a dragon-slayer flies, via dragon", flightUnlocked(free, true).via === "dragon");
  check("flight: paid names it when both are true", flightUnlocked(paid, true).via === "paid");
  const s = new Subspace();
  check("the dragon flag starts unraised", s.dragonKilled === false);
  s.setDragonKilled(true);
  check("raising the dragon flag is written in the log",
    s.dragonKilled === true && s.wal.some((w) => w.op === "dragon"));
}

// --- EE 1034: item purpose + view-side wiring ----------------------------------
{
  for (const kind of ["sword", "lance", "swift", "bright", "ward"]) {
    check(`item purpose: the ${kind} carries a use line`,
      typeof ITEM_DEFS[kind].use === "string" && ITEM_DEFS[kind].use.length > 10);
  }
  check("the sword's use names the strike", ITEM_DEFS.sword.use.includes("Strike"));
  const game = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  const page = readFileSync(new URL("./page3.html", import.meta.url), "utf8");
  check("the view composes the how from live bindings",
    game.includes("function itemUseLine(def)") && game.includes("keyName(BIND.equip)"));
  check("the field guide stands in the board",
    game.includes("renderFieldGuide()") && page.includes('id="board-guide"'));
  check("the purse stands in the page and minting is seen",
    page.includes('id="purse"') && game.includes("coinFloater") && game.includes("pursefill"));
  check("battle cues are wired from the sfx kit",
    game.includes("battleIn()") && game.includes("battleDrone") && game.includes("function battleStep(now)"));
  check("flight is a remappable binding, default H",
    game.includes('{ id: "fly", label: "Fly", def: "KeyH" }'));
  check("the tunnel transit is walked, and the warp is gone",
    game.includes("tunnelProgress") && game.includes("ensureTunnelsForLink") &&
    !game.includes("buildWarpPass") && !game.includes("uWarp"));
}
'''

for d in sys.argv[1:]:
    p = d + "/test3.mjs"
    s = open(p).read()
    s = rep(s,
      '  gravityShiftLine, parseGravityScroll, latestGravityByRealm, gravityShiftAllowed,',
      '  gravityShiftLine, parseGravityScroll, latestGravityByRealm, gravityShiftAllowed,\n'
      '  TUNNEL_LEN, TUNNEL_BLOCKS, makeTunnel, tunnelLine, tunnelRetireLine,\n'
      '  parseTunnelScroll, resolveTunnels, tunnelKey, tunnelBlockAt, tunnelProgress, tunnelServes,')
    s = rep(s,
      '  LADDER_RUNGS, LADDER_BEAT, rungById, ownsRung, buyRung, grantRung,',
      '  LADDER_RUNGS, LADDER_BEAT, rungById, ownsRung, buyRung, grantRung,\n'
      '  flightUnlocked,')
    s = rep(s,
      '  check("the warp is real: the frame renders through the warp pass, streaks and all",\n'
      '    g.includes("function renderFrame(now, dt)") && g.includes("uWarp") &&\n'
      '    g.includes("buildStreaks()") && g.includes("WARP_TRANSIT_MS = 2600"));',
      '  check("EE 1034: the warp is gone — the frame renders straight, the tunnel is geometry",\n'
      '    g.includes("function renderFrame(now, dt)") && !g.includes("uWarp") &&\n'
      '    !g.includes("buildStreaks()") && !g.includes("WARP_TRANSIT_MS") &&\n'
      '    g.includes("tunnelCoord") && g.includes("ensureTunnelsForLink"));')
    s = rep(s,
      '\nconsole.log(`\\n${pass} passed, ${fail} failed`);',
      PINS + '\nconsole.log(`\\n${pass} passed, ${fail} failed`);')
    open(p, "w").write(s)
    print("test3.mjs EE 1034 pins added in", d)
