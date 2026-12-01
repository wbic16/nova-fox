// F-GAME-61 probe: reference-pattern sim against a world.js module.
// Usage: node probe-fgame61.mjs <path-to-world.js>
// Reference play pattern (verbatim, fixture F-GAME-61 / brief):
//   the fox carries the Star Lance; he stands at slam reach (an
//   adjacent cell to the guardian) for the whole fight and does not
//   dodge; he releases exactly ONE charged strike per exposure
//   window — the charge built during the preceding telegraph/slam
//   (CHARGE_MS ≈ one tick at the code's calibration; the taught
//   pattern is read-the-tell, then release — chaining multiple
//   charged releases inside one window is outside this reference
//   pattern); he uses no healing items. Strikes resolve through
//   the real guardianStrikeDamage + strikeMonster path; fox damage
//   is counted from the real offense (slam hits per game3's rule;
//   shadow-spit hits per _fightTick's real range/arc resolution).
const W = await import(process.argv[2]);
const { Subspace, guardianStrikeDamage, monsterActionDamage } = W;

export function simGuardianFight() {
  const s = new Subspace();
  s.getScroll("nova", 0, 0);
  s.monsters.length = 0;
  const g = s.spawnMonster("nova", 27, 19, "guardian");
  const foxCell = { x: 26, y: 19 }; // adjacent west of the guardian's post
  const fox = { realmId: "nova", bx: foxCell.x * 2 + 1, bz: foxCell.y * 2 + 1 };
  let ticks = 0, wakeTick = -1, killTick = -1, dmgTaken = 0, strikes = 0;
  let lastSlamTick = -1, struckThisWindow = false;
  s.drainFightEvents();
  while (g.alive && ticks < 10000) {
    s.tick(fox);
    ticks++;
    if (wakeTick < 0 && g.boss && g.boss.state !== "guard") wakeTick = ticks;
    // shadow-spit (and any fight-clock offense) via the real events
    for (const ev of s.drainFightEvents()) {
      if (ev.monsterId === g.id && ev.action === "shadow-spit") dmgTaken += ev.damage;
    }
    // slam, per game3.js stepGuardianSlam's rule: a new slamTick, the
    // fox within 1 cell (Chebyshev) of slamCell, low enough (he stands
    // on the hall floor throughout) -> monsterActionDamage(g, 4).
    if (g.boss && g.boss.slamTick > lastSlamTick) {
      lastSlamTick = g.boss.slamTick;
      const sc = g.boss.slamCell;
      if (sc && Math.abs(foxCell.x - sc.gx) <= 1 && Math.abs(foxCell.y - sc.gy) <= 1) {
        dmgTaken += monsterActionDamage(g, 4);
      }
    }
    if (!g.boss || g.boss.state !== "exposed") struckThisWindow = false;
    if (g.alive && g.boss && g.boss.state === "exposed" && !struckThisWindow) {
      struckThisWindow = true;
      strikes++;
      const landed = guardianStrikeDamage(g, { damage: 2, charged: true }); // Star Lance damage 2, charged
      let killed = false;
      for (let d = 0; d < landed && !killed; d++) killed = s.strikeMonster(g, foxCell);
      if (killed) killTick = ticks;
    }
  }
  return { ttk: killTick - wakeTick, dmgTaken, strikes, hp0: undefined, ticks, alive: g.alive, finalHp: g.hp };
}

const a = simGuardianFight();
const b = simGuardianFight();
console.log(JSON.stringify({ run1: a, run2: b, deterministic: JSON.stringify(a) === JSON.stringify(b) }));
