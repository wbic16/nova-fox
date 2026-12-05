// CAND-FH2-1 pre-registered pins — run against a tree dir: node pin-dist.mjs <treeDir> <serverMjs>
// PIN-DIST-1/2 behavioural via extracted monsterDistFor; PIN-DIST-3 source. Exit 1 if any pin fails.
import { readFileSync } from "node:fs";
const [tree, serverPath] = process.argv.slice(2);
const game = readFileSync(tree + "/game3.js", "utf8");
const server = readFileSync(serverPath, "utf8");
let pass = 0, fail = 0;
const check = (name, ok, detail="") => { console.log((ok?"PASS ":"FAIL ") + name + (detail?" — "+detail:"")); ok?pass++:fail++; };
// staged geometry (Harvest 2): fox blocks (35.7,24.3); bouncer cell (17,13)
const fox = { x: 35.7, z: 24.3 };
const mon = { gx: 17, gy: 13 };
const posOf = (m) => ({ x: m.gx * 2 + 1.5, z: m.gy * 2 + 1.5 }); // monsterWorldPos centre formula (game3.js:7567)
let distFor = null;
const i = game.indexOf("function monsterDistFor");
if (i >= 0) { const src = game.slice(i, game.indexOf("\nfunction ", i + 10) > 0 ? game.indexOf("\nfunction ", i + 10) : i + 400); try { distFor = new Function(src + "; return monsterDistFor;")(); } catch(e) { console.log("extract error", e.message); } }
const d = distFor ? distFor(mon, fox, posOf) : null;
check("PIN-DIST-1 monsterDistFor returns 3.2 blocks (+/-0.05) for the Harvest-2 pair", d !== null && Math.abs(d - 3.206) <= 0.05, "got " + d);
// fight-layer agreement: halved surface dist vs Euclidean cell distance; lunge-range monster never >6 blocks
const cellOfBlock = (b) => Math.floor(b / 2);
const pcx = cellOfBlock(Math.floor(fox.x)), pcy = cellOfBlock(Math.floor(fox.z));
const cellEuclid = Math.hypot(mon.gx - pcx, mon.gy - pcy);
const cheb = Math.max(Math.abs(mon.gx - pcx), Math.abs(mon.gy - pcy));
check("PIN-DIST-2 surface dist/2 agrees with fight-layer cell distance (<=0.75 cells) and lunge-range (Chebyshev<=2) reports <=6 blocks",
  d !== null && Math.abs(d/2 - cellEuclid) <= 0.75 && (cheb > 2 || d <= 6), `dist=${d} cellEuclid=${cellEuclid} cheb=${cheb}`);
// second staged pair: fox (10,20), monster cell (7,9) -> world (15.5,19.5) -> dist hypot(5.5,-0.5)=5.523
const d2 = distFor ? distFor({gx:7,gy:9}, {x:10,z:20}, posOf) : null;
check("PIN-DIST-2b second staged pair returns 5.5 blocks (+/-0.05)", d2 !== null && Math.abs(d2 - 5.523) <= 0.05, "got " + d2);
const nearSrc = game.slice(game.indexOf("monstersNear:"), game.indexOf("monstersNear:") + 600);
check("PIN-DIST-3a monstersNear carries dist via monsterDistFor", nearSrc.includes("dist:") && nearSrc.includes("monsterDistFor"), nearSrc.slice(0,120).replace(/\n/g," "));
check("PIN-DIST-3b server.mjs has no mixed-unit hypot(m.gx - pos.x, m.gy - pos.z)", !server.includes("Math.hypot(m.gx - pos.x, m.gy - pos.z)"));
console.log(`\n${pass} passed, ${fail} failed`);
process.exit(fail ? 1 : 0);
