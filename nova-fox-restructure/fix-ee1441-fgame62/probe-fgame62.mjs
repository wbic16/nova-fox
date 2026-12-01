// F-GAME-62 probe: prints the exact cone-sim numbers behind the
// test3.mjs pins, plus the forcing numbers for the design call
// (old station; new station at the old rate; shipped rate sweep).
// Run from builds/demo88: node /tmp/probe-fgame62.mjs
import { joyAnchor, JOY_ANCHOR_AHEAD, JOY_ANCHOR_SIDE, JOY_ANCHOR_UP, JOY_FOLLOW_RATE } from "./world.js";

const EYE_UP = 1.62, PITCH = -0.05, HALF = 37;
const coneAngleDeg = (fox, yaw, p) => {
  const cp = Math.cos(PITCH);
  const fx = -cp * Math.sin(yaw), fy = Math.sin(PITCH), fz = -cp * Math.cos(yaw);
  const vx = p.x - fox.x, vy = p.y - (fox.y + EYE_UP), vz = p.z - fox.z;
  const n = Math.hypot(vx, vy, vz);
  return Math.acos(Math.min(1, Math.max(-1, (vx * fx + vy * fy + vz * fz) / n))) * 180 / Math.PI;
};
// anchorFn(fox, yaw) -> point; rate = chase rate; bob on target y.
const chaseWorst = (anchorFn, rate, mode, durS = 8) => {
  const DT = 1 / 60;
  let fox = { x: 0, y: 20, z: 0 }, yaw = 0;
  let joy = anchorFn(fox, yaw);
  let worst = 0;
  for (let i = 0; i < durS * 60; i++) {
    const t = (i + 1) * DT;
    if (mode === "run") fox = { x: fox.x - Math.sin(yaw) * 6.8 * DT, y: 20, z: fox.z - Math.cos(yaw) * 6.8 * DT };
    else yaw += (mode === "turnL" ? 1.5 : -1.5) * DT;
    const a = anchorFn(fox, yaw);
    const ty = a.y + Math.sin((t * 1000) / 340) * 0.12;
    const k = 1 - Math.exp(-rate * DT);
    joy = { x: joy.x + (a.x - joy.x) * k, y: joy.y + (ty - joy.y) * k, z: joy.z + (a.z - joy.z) * k };
    worst = Math.max(worst, coneAngleDeg(fox, yaw, joy));
  }
  return worst;
};
const restWorst = (anchorFn) => {
  const pos = { x: 10, y: 20, z: -4 };
  let w = 0;
  for (let i = 0; i < 360; i++) { const yaw = i * Math.PI / 180; w = Math.max(w, coneAngleDeg(pos, yaw, anchorFn(pos, yaw))); }
  return w;
};
const oldAnchor = (pos, yaw) => { // the EE 1427 station: back 1.15, side 0.95, up 2.35
  const sx = Math.sin(yaw), cz = Math.cos(yaw);
  return { x: pos.x + sx * 1.15 + cz * 0.95, y: pos.y + 2.35, z: pos.z + cz * 1.15 - sx * 0.95 };
};
const f = (x) => x.toFixed(2);
console.log(`shipped constants: ahead=${JOY_ANCHOR_AHEAD} side=${JOY_ANCHOR_SIDE} up=${JOY_ANCHOR_UP} rate=${JOY_FOLLOW_RATE} (cone half-angle ${HALF}deg)`);
console.log(`OLD station (back 1.15, rate 3.2): rest=${f(restWorst(oldAnchor))} run=${f(chaseWorst(oldAnchor, 3.2, "run"))} turnL=${f(chaseWorst(oldAnchor, 3.2, "turnL"))} turnR=${f(chaseWorst(oldAnchor, 3.2, "turnR"))}`);
console.log(`NEW station at OLD rate 3.2:       rest=${f(restWorst(joyAnchor))} run=${f(chaseWorst(joyAnchor, 3.2, "run"))} turnL=${f(chaseWorst(joyAnchor, 3.2, "turnL"))} turnR=${f(chaseWorst(joyAnchor, 3.2, "turnR"))}`);
for (const r of [5, 6, 7, 8, 10]) {
  console.log(`NEW station at rate ${r}: run=${f(chaseWorst(joyAnchor, r, "run"))} turnL=${f(chaseWorst(joyAnchor, r, "turnL"))} turnR=${f(chaseWorst(joyAnchor, r, "turnR"))}`);
}
console.log(`SHIPPED (rate ${JOY_FOLLOW_RATE}): rest=${f(restWorst(joyAnchor))} run=${f(chaseWorst(joyAnchor, JOY_FOLLOW_RATE, "run"))} turnL=${f(chaseWorst(joyAnchor, JOY_FOLLOW_RATE, "turnL"))} turnR=${f(chaseWorst(joyAnchor, JOY_FOLLOW_RATE, "turnR"))}`);
console.log(`run steady-state lag at shipped rate: ${(6.8 / JOY_FOLLOW_RATE).toFixed(2)} blocks (was ${(6.8 / 3.2).toFixed(2)} at 3.2)`);
