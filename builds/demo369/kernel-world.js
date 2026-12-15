// ---------- the kernel + world engine (EXTRACT-5A, EE 4881) -----------------
// ENGINE EXTRACTION item 5, sub-unit 5A: the game-agnostic kernel (E1)
// and world (E2) machinery, behind ONE named boundary — this file, the
// KW-ENGINE. The game (game3.js) consumes it; the engine holds NO Nova Fox
// facts: no realm, block, portal code, body size or tuning value lives
// here. Every such fact is a parameter the game passes in (the fox's
// half-width and height, its fall substep, the frame-time cap, and the
// solidity oracle over its own block grid).
//
// Pure logic, like persistence.js / identity.js: no DOM, no THREE, no
// clock of its own. build3.py appends it to the world part (one scope,
// `export ` stripped), inside its marked # KW-ENGINE block; tests import
// it directly.
//
// Behaviour-preserving: every function below is the game's shipped code
// with its Nova constants lifted to parameters (PIN-EX5A-* execute the
// engine against the pristine game's own functions on the same inputs).

export const KW_ENGINE = "kernel-world/1";

// ===== E1 — kernel ===========================================================

// The game loop's frame step: seconds since the last frame, capped so a
// stalled tab (or a breakpoint) never hands the simulation one huge step.
export function kernelFrameDt(nowMs, lastMs, maxDtS) {
  return Math.min(maxDtS, (nowMs - lastMs) / 1000);
}

// Stage sizing: the drawing size and aspect for a holder of w x h CSS
// pixels, or null while the holder has no area (hidden / not laid out) —
// the caller then leaves the camera and canvas as they stand.
export function kernelStageSize(w, h) {
  if (!w || !h) return null;
  return { w, h, aspect: w / h };
}

// ===== E2 — world engine =====================================================

// A body's axis-aligned box on the block grid. `gravDir` > 0: down is -y,
// the body stands on its feet at pos.y; otherwise down is +y and the feet
// are the TOP of the box (inverted gravity).
export function worldBodyBox(pos, gravDir, half, height) {
  const minY = gravDir > 0 ? pos.y : pos.y - height;
  return {
    minX: pos.x - half, maxX: pos.x + half,
    minY, maxY: minY + height,
    minZ: pos.z - half, maxZ: pos.z + half,
  };
}

// Does the box overlap any solid cell? `solidAt(x, y, z)` is the game's
// own oracle over its block grid (the engine knows no block names).
export function worldBoxHitsSolid(b, solidAt) {
  const x0 = Math.floor(b.minX), x1 = Math.floor(b.maxX - 1e-7);
  const y0 = Math.floor(b.minY), y1 = Math.floor(b.maxY - 1e-7);
  const z0 = Math.floor(b.minZ), z1 = Math.floor(b.maxZ - 1e-7);
  for (let y = y0; y <= y1; y++)
    for (let x = x0; x <= x1; x++)
      for (let z = z0; z <= z1; z++)
        if (solidAt(x, y, z)) return true;
  return false;
}

// Move a body along one axis against the grid; returns true when it hit.
// body = { pos, gravDir, half, height } — pos is moved IN PLACE. A vertical
// move longer than maxStep is substepped so a fast fall never tunnels
// through a one-block floor. On a hit the body is clamped to the face of
// the block it met (gravity-aware on y); if it still overlaps (a corner
// case) the move is reverted whole.
export function worldMoveAxis(body, axis, delta, solidAt, maxStep) {
  if (delta === 0) return false;
  if (axis === "y" && Math.abs(delta) > maxStep) {
    const steps = Math.ceil(Math.abs(delta) / maxStep);
    let hit = false;
    for (let i = 0; i < steps; i++) {
      if (worldMoveAxis(body, "y", delta / steps, solidAt, maxStep)) { hit = true; break; }
    }
    return hit;
  }
  const pos = body.pos, half = body.half, height = body.height;
  const box = () => worldBodyBox(pos, body.gravDir, half, height);
  pos[axis] += delta;
  if (!worldBoxHitsSolid(box(), solidAt)) return false;
  const b = box();
  if (axis === "x") {
    pos.x = delta > 0 ? Math.floor(b.maxX) - half - 1e-4 : Math.floor(b.minX) + 1 + half + 1e-4;
  } else if (axis === "z") {
    pos.z = delta > 0 ? Math.floor(b.maxZ) - half - 1e-4 : Math.floor(b.minZ) + 1 + half + 1e-4;
  } else if (body.gravDir > 0) {
    pos.y = delta > 0 ? Math.floor(b.maxY) - height - 1e-4 : Math.floor(b.minY) + 1 + 1e-4;
  } else {
    // Feet are the TOP of the box when down is up: moving up, the feet
    // stop at the block's bottom face.
    pos.y = delta > 0 ? Math.floor(b.maxY) - 1e-4 : Math.floor(b.minY) + 1 + height + 1e-4;
  }
  if (worldBoxHitsSolid(box(), solidAt)) pos[axis] -= delta;
  return true;
}

// One frame of gravity on a vertical velocity: the pull (units/s², in the
// body's down, signed by the caller's gravity model) and a symmetric
// terminal speed. The game's gravity model (its dial, ripple and inverted
// down) computes perSec/terminal; the engine only integrates and clamps.
export function worldGravityApply(vy, perSec, terminal, dt) {
  vy -= perSec * dt;
  if (vy > terminal) vy = terminal;
  if (vy < -terminal) vy = -terminal;
  return vy;
}
