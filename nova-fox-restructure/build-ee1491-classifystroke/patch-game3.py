#!/usr/bin/env python3
import pathlib, sys
p = pathlib.Path(sys.argv[1])
src = p.read_text()
old = """  const path = [...pts, pts[0]];
  let corners = 0;
  const stride = Math.max(1, Math.floor(path.length / 28));
  let prevDir = null, refractory = 0;
  for (let i = stride; i < path.length; i += stride) {
    const a = path[i - stride], b = path[i];
    const dir = Math.atan2(b.y - a.y, b.x - a.x);
    if (prevDir !== null) {
      let d = Math.abs(dir - prevDir);
      if (d > Math.PI) d = 2 * Math.PI - d;
      if (d > 0.8 && refractory === 0) { corners++; refractory = 1; }
      else if (refractory > 0) refractory--;
    }
    prevDir = dir;
  }
"""
new = """  const path = [...pts, pts[0]];
  let corners = 0;
  const stride = Math.max(1, Math.floor(path.length / 28));
  let prevDir = null, refractory = 0, firstDir = null, lastIdx = 0;
  for (let i = stride; i < path.length; i += stride) {
    const a = path[i - stride], b = path[i];
    const dir = Math.atan2(b.y - a.y, b.x - a.x);
    if (firstDir === null) firstDir = dir;
    if (prevDir !== null) {
      let d = Math.abs(dir - prevDir);
      if (d > Math.PI) d = 2 * Math.PI - d;
      if (d > 0.8 && refractory === 0) { corners++; refractory = 1; }
      else if (refractory > 0) refractory--;
    }
    prevDir = dir;
    lastIdx = i;
  }
  // Closing sample: if the strided walk stopped short of the
  // appended start point, take one final direction into it (a
  // zero-length hop carries no direction and is skipped), through
  // the same comparison/refractory logic — so the closing edge's
  // direction is the true last-edge direction.
  if (lastIdx !== path.length - 1) {
    const a = path[lastIdx], b = path[path.length - 1];
    if (Math.hypot(b.x - a.x, b.y - a.y) > 0) {
      const dir = Math.atan2(b.y - a.y, b.x - a.x);
      if (prevDir !== null) {
        let d = Math.abs(dir - prevDir);
        if (d > Math.PI) d = 2 * Math.PI - d;
        if (d > 0.8 && refractory === 0) { corners++; refractory = 1; }
        else if (refractory > 0) refractory--;
      }
      prevDir = dir;
    }
  }
  // Seam turn: the walk is cyclic — count the turn at the start
  // point between the closing edge (prevDir) and the first edge
  // (firstDir), under the identical wrap, threshold, and refractory
  // rules. A mid-edge start is near-collinear there and counts
  // nothing; a vertex start counts that vertex's true turn once.
  if (prevDir !== null && firstDir !== null) {
    let d = Math.abs(prevDir - firstDir);
    if (d > Math.PI) d = 2 * Math.PI - d;
    if (d > 0.8 && refractory === 0) corners++;
  }
"""
assert src.count(old) == 1, f"old block count = {src.count(old)}"
p.write_text(src.replace(old, new))
print("game3.js patched")
