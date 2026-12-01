// Prototype: old vs new classifyStroke corner walk
function makeClassify(patched) {
  const gesture = {};
  return function classifyStroke(pts) {
    if (!pts || pts.length < 6) return null;
    gesture._raw = pts;
    let minX = 1e9, maxX = -1e9, minY = 1e9, maxY = -1e9, len = 0;
    for (let i = 0; i < pts.length; i++) {
      const p = pts[i];
      minX = Math.min(minX, p.x); maxX = Math.max(maxX, p.x);
      minY = Math.min(minY, p.y); maxY = Math.max(maxY, p.y);
      if (i) len += Math.hypot(p.x - pts[i - 1].x, p.y - pts[i - 1].y);
    }
    const w = maxX - minX, h = maxY - minY;
    if (Math.max(w, h) < 40 || len < 120) return null;
    const gap = Math.hypot(pts[0].x - pts[pts.length - 1].x, pts[0].y - pts[pts.length - 1].y);
    const closed = gap < 0.3 * Math.max(w, h) + 18;
    if (!closed) return null;
    const path = [...pts, pts[0]];
    let corners = 0;
    const stride = Math.max(1, Math.floor(path.length / 28));
    if (!patched) {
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
    } else {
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
        prevDir = dir; lastIdx = i;
      }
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
      if (prevDir !== null && firstDir !== null) {
        let d = Math.abs(prevDir - firstDir);
        if (d > Math.PI) d = 2 * Math.PI - d;
        if (d > 0.8 && refractory === 0) corners++;
      }
    }
    if (corners <= 2) return "circle";
    if (corners === 3) return "triangle";
    return "diamond";
  };
}
const oldC = makeClassify(false), newC = makeClassify(true);
// generators
function poly(verts, stepsPerEdge, startVertex = 0) {
  // verts without closing duplicate; rotate so start at startVertex, sample edges
  const V = verts.map((_, i) => verts[(i + startVertex) % verts.length]);
  const pts = [];
  for (let v = 0; v < V.length; v++) {
    const a = V[v], b = V[(v + 1) % V.length];
    for (let i = 0; i < stepsPerEdge; i++) pts.push({ x: a[0] + (b[0]-a[0])*(i/stepsPerEdge), y: a[1] + (b[1]-a[1])*(i/stepsPerEdge) });
  }
  // NOTE: no exact closing duplicate — real strokes end one step
  // short of the start (points are kept only after >5px moves).
  return pts;
}
function polyMidEdge(verts, stepsPerEdge) {
  // start at midpoint of first edge
  const mid = [(verts[0][0]+verts[1][0])/2, (verts[0][1]+verts[1][1])/2];
  const seq = [mid, verts[1], ...verts.slice(2), verts[0], mid];
  const pts = [];
  for (let v = 0; v < seq.length - 1; v++) {
    const a = seq[v], b = seq[v+1];
    const steps = Math.max(2, Math.round(stepsPerEdge * Math.hypot(b[0]-a[0], b[1]-a[1]) / 200));
    for (let i = 0; i < steps; i++) pts.push({ x: a[0] + (b[0]-a[0])*(i/steps), y: a[1] + (b[1]-a[1])*(i/steps) });
  }
  return pts;
}
function circlePts(n, startAngle, r=120, cx=200, cy=200) {
  const pts = [];
  for (let i = 0; i < n; i++) { const t = startAngle + i * 2*Math.PI/n; pts.push({x: cx + r*Math.cos(t), y: cy + r*Math.sin(t)}); }
  return pts;
}
const TRI = [[200,80],[360,320],[40,320]];
const DIA = [[200,60],[380,200],[200,340],[20,200]];
const cases = [];
for (let s=0;s<3;s++) cases.push([`tri vertex${s} steps14`, poly(TRI,14,s), "triangle"]);
for (let s=0;s<3;s++) cases.push([`tri vertex${s} steps7`, poly(TRI,7,s), "triangle"]);
for (let s=0;s<3;s++) cases.push([`tri vertex${s} steps5`, poly(TRI,5,s), "triangle"]);
cases.push(["tri mid-edge", polyMidEdge(TRI,14), "triangle"]);
cases.push(["diamond vertex0 steps12", poly(DIA,12,0), "diamond"]);
cases.push(["diamond vertex1 steps12", poly(DIA,12,1), "diamond"]);
cases.push(["diamond mid-edge steps8", polyMidEdge(DIA,8), "diamond"]);
cases.push(["diamond mid-edge steps12 (accepted residual, stride dilution)", polyMidEdge(DIA,12), "diamond"]);
cases.push(["circle start0 n40", circlePts(40,0), "circle"]);
cases.push(["circle start90 n40", circlePts(40,Math.PI/2), "circle"]);
cases.push(["circle start37 n24", circlePts(24,0.65), "circle"]);
cases.push(["open line", Array.from({length:20},(_,i)=>({x:50+i*15,y:100})), null]);
cases.push(["small tri", poly([[200,200],[210,220],[190,220]],5,0), null]);
cases.push(["too few", poly(TRI,1,0).slice(0,5), null]);
// long stroke stride>1: steps 30 per edge = 91 pts, stride 3
for (let s=0;s<3;s++) cases.push([`tri vertex${s} steps30 stride>1`, poly(TRI,30,s), "triangle"]);
cases.push(["diamond vertex0 steps25 stride>1", poly(DIA,25,0), "diamond"]);
let fails=0;
for (const [name, pts, want] of cases) {
  const o = oldC(pts.map(p=>({...p}))), n = newC(pts.map(p=>({...p})));
  const ok = n===want;
  if (!ok) fails++;
  console.log(`${ok?"OK ":"FAIL"} ${name}: want=${want} new=${n} old=${o} npts=${pts.length}`);
}
console.log(`proto fails=${fails}`);
