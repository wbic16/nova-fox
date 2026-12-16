// PORT-168LAG (EE 4878): PIN-168L-* — the Workshop arrival, executed.
// Will's playtest ruling (EE 3046): "significant lag getting into the
// workshop at 168". Measured EE 4878 (DIAGNOSIS-PORT-168LAG.md): the
// Workshop-only arrival work is syncViewports (via identityEnterRealm
// in doCross), which built EVERY viewport pane's far scene — 9 chunk
// gens + 9 chunk meshes + critters/items — and rendered it once, all
// in the crossing frame: one full pane per realm visited. The fix
// hangs the frames at sync and drains each pane's build as queued
// steps, one step per later frame, from renderFrame.
// These pins EXECUTE the arrival: they extract the tree's own viewport
// section (viewportGroup .. syncViewports and everything between),
// renderFrame, identityEnterRealm and identityLeaveWorkshop VERBATIM
// from its game3.js and drive them frame by frame — animate()'s order:
// `now` is read, the crossing runs (identityEnterRealm), then
// renderFrame(now) — against counting stubs for the three.js / world
// seams and the tree's REAL identity.js (viewportList, viewportPlacements,
// viewportLookView, noteVisited). Work is counted, never timed: chunk
// gens, chunk meshes, pane assemblies, pane render-target renders, the
// destination neighbourhood raises and the scrolls they generate.
// FALSIFIER: if the crossing frame into the Workshop builds any pane
// work (a chunk gen, a chunk mesh, an assembly, a pane render), or any
// frame of the arrival builds more than one chunk mesh or assembles
// more than one pane, the hitch is back — PIN-168L-1/2 fail. On the
// pre-fix baseline (pristine demo368) exactly that happens: the
// crossing frame builds every pane. The GUARDS (3: the room settles
// whole; 4: a control realm's arrival does no viewport work; 5:
// leaving mid-build leaves no work and no meshes behind) pass on both.
// runPort168Lag(gameUrl) returns { pins: [...], room } — room is the
// settled Workshop's structure, for the cross-tree equality pin.
import { readFileSync } from "node:fs";

export async function runPort168Lag(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const I = await import(new URL("./identity.js", gameUrl).href);
  const between = (from, to) => {
    const i = g.indexOf(from), j = i >= 0 ? g.indexOf(to, i) : -1;
    return i >= 0 && j > i ? g.slice(i, j) : null;
  };
  const fnSlice = (sig) => {
    const i = g.indexOf(sig);
    if (i < 0) return null;
    const j = g.indexOf("\n}", i);
    return j > i ? g.slice(i, j + 2) : null;
  };
  const section = between("let viewportGroup = null;", "function viewportAimed()");
  const renderFrameSrc = fnSlice("function renderFrame(now, dt)");
  const enterSrc = fnSlice("function identityEnterRealm(realmId)");
  const leaveSrc = fnSlice("function identityLeaveWorkshop(realmId)");
  if (!section || !renderFrameSrc || !enterSrc || !leaveSrc) {
    pin("PIN-168L-0: the arrival path extracts from this tree", false,
      `section=${!!section} renderFrame=${!!renderFrameSrc} enter=${!!enterSrc} leave=${!!leaveSrc}`);
    return { pins, room: null };
  }

  // --- one sandbox per scenario: the tree's own arrival code, executed ---
  function sandbox(identity) {
    const C = { dest: 0, neigh: 0, scroll: 0, gen: 0, mesh: 0, assemble: 0, paneRender: 0, mainRender: 0, disposed: 0 };
    let T = 1000;
    const performance = { now: () => (T += 0.25) };
    class Obj {
      constructor() { this.children = []; this.parent = null; this.visible = true; this.userData = {};
        const v = () => ({ x: 0, y: 0, z: 0, set(x, y, z) { this.x = x; this.y = y; this.z = z; } });
        this.position = v(); this.rotation = { x: 0, y: 0, z: 0 }; }
      add(o) { this.children.push(o); o.parent = this; return this; }
      remove(o) { const i = this.children.indexOf(o); if (i >= 0) this.children.splice(i, 1); o.parent = null; return this; }
      traverse(fn) { fn(this); for (const c of [...this.children]) c.traverse(fn); }
      lookAt() {}
    }
    const disposable = (tag) => ({ tag, dispose() { C.disposed++; this.disposedAt = (this.disposedAt || 0) + 1; } });
    const THREE = {
      DoubleSide: 2,
      Group: class extends Obj {}, Scene: class extends Obj {},
      Mesh: class extends Obj { constructor(geo, mat) { super(); this.geometry = geo; this.material = mat; } },
      BoxGeometry: class { constructor() { Object.assign(this, disposable("box")); } },
      PlaneGeometry: class { constructor() { Object.assign(this, disposable("plane")); } },
      MeshBasicMaterial: class { constructor(o) { Object.assign(this, disposable("mat"), o || {}); } },
      Color: class { constructor(c) { this.c = c; } },
      Fog: class { constructor() {} },
      HemisphereLight: class extends Obj {}, DirectionalLight: class extends Obj {},
      PerspectiveCamera: class extends Obj {},
      WebGLRenderTarget: class { constructor(w, h) { this.w = w; this.h = h; this.texture = { rt: this }; Object.assign(this, { dispose() { C.disposed++; } }); } },
    };
    let curRT = null;
    const renderer = {
      setRenderTarget(rt) { curRT = rt; },
      render(scn) { if (curRT) C.paneRender++; else C.mainRender++; },
    };
    const scene = new THREE.Scene();
    const camera = new THREE.PerspectiveCamera();
    const state = { realm: "nova", viewportLook: null, charms: {}, pos: { x: 8.5, y: 20, z: 8.5 } };
    const raised = new Set(); // a scroll is raised (generated) once; later calls find it
    const sub = { monsters: [], items: [], monsterVisible: () => true,
      getScroll: (r, sx, sy) => { const k = `${r}:${sx},${sy}`; if (!raised.has(k)) { raised.add(k); C.scroll++; } return {}; } };
    const CHUNK = 16;
    const ARRIVAL = { nova: { x: 8, z: 8 }, ashfall: { x: 8, z: 8 }, logos: { x: 8, z: 8 }, workshop: { x: 8, z: 8 } };
    const portalDestInfo = (t) => {
      C.dest++;
      const bx = t.type === "point" ? t.bx : (ARRIVAL[t.realmId] || { x: 8 }).x;
      const bz = t.type === "point" ? t.bz : (ARRIVAL[t.realmId] || { z: 8 }).z;
      return { realmId: t.realmId, bx, bz, sx: Math.floor(bx / 32), sy: Math.floor(bz / 32) };
    };
    const genChunk = (s, realmId, cx, cz) => { C.gen++; return { realmId, cx, cz }; };
    const chunkGroups = [];
    const buildChunkMesh = (cx, cz, data, opts) => {
      C.mesh++;
      const grp = new THREE.Group();
      chunkGroups.push(grp);
      grp.userData.chunk = `${opts.realmId}:${cx},${cz}`;
      grp.add(new THREE.Mesh(disposable("chunkgeo"), disposable("chunkmat")));
      return grp;
    };
    const stubs = {
      THREE, renderer, scene, camera, state, identity, sub, CHUNK, ARRIVAL, performance,
      viewportList: I.viewportList, viewportPlacements: I.viewportPlacements,
      viewportLookView: I.viewportLookView, noteVisited: I.noteVisited,
      clearRescue: I.clearRescue, beginLife: I.beginLife,
      portalDestInfo, genChunk, buildChunkMesh,
      ensureNeighborhood: (r, sx, sy) => { C.neigh++; for (let dy = -1; dy <= 1; dy++) for (let dx = -1; dx <= 1; dx++) sub.getScroll(r, sx + dx, sy + dy, true); },
      viewPalette: () => ({ void: 0, hemiI: 1 }),
      viewLight: () => ({ fogColor: 0, fogNear: 1, fogFar: 2, hemiSky: 0, hemiGround: 0, sunColor: 0, sunI: 1, sunPosition: [0, 1, 0] }),
      atlasForRealm: (r) => ({ atlas: r }),
      monsterWorldPos: () => ({ x: 0, y: 0, z: 0 }), buildMonsterMesh: () => new THREE.Group(),
      itemWorldPos: () => ({ x: 0, y: 0, z: 0 }), buildItemMesh: () => new THREE.Group(),
      surfaceStandY: () => 20,
      q6RenderDeathRecord: () => {}, ba3RenderSandWork: () => {}, ba2RenderSlopeRecord: () => {},
      lastHardcoreDeathShape: null,
      scentSurfaceTint: (c) => c, scentSurfaceClass: () => "frame",
      renderViewportLook: () => {}, portalView: null,
      qgPlaceForRealm: () => null, qgNotePlace: () => {}, qgNoteRealmVisit: () => {},
      persistIdentity: () => {},
    };
    // Wrap the bare assembly: count buildViewportPaneView calls by
    // renaming the tree's own definition and calling through.
    const sectionCounted = section.replace("function buildViewportPaneView(vp) {",
      "function buildViewportPaneView(vp) { __C.assemble++; return __bvpv(vp); }\nfunction __bvpv(vp) {");
    const names = Object.keys(stubs);
    const body = `${sectionCounted}\n${renderFrameSrc}\n${enterSrc}\n${leaveSrc}\n` +
      `return { syncViewports, renderFrame, identityEnterRealm, identityLeaveWorkshop,
        panes: viewportPanes, meshes: viewportMeshes, group: () => viewportGroup,
        queueLen: () => (typeof viewportBuildQueue !== "undefined" ? viewportBuildQueue.length : 0) };`;
    const api = new Function(...names, "__C", body)(...names.map((n) => stubs[n]), C);
    const snap = () => ({ ...C });
    const delta = (a, b) => ({ dest: b.dest - a.dest, neigh: b.neigh - a.neigh, scroll: b.scroll - a.scroll, gen: b.gen - a.gen, mesh: b.mesh - a.mesh, assemble: b.assemble - a.assemble, paneRender: b.paneRender - a.paneRender });
    // animate()'s order: now is read, the crossing (if any) runs, then renderFrame(now).
    const frame = (crossing) => {
      const a = snap();
      const now = performance.now();
      if (crossing) crossing();
      api.renderFrame(now, 0.016);
      return delta(a, snap());
    };
    return { api, C, frame, state, scene, chunkGroups };
  }

  const roomOf = (sb) => ({
    panes: sb.api.panes.map((p) => ({
      realmId: p.vp.realmId, golden: !!p.vp.golden, held: !!p.held,
      live: !!p.view, rendered: !!p.view && p.view.renders >= 1,
      chunks: p.view ? p.view.scene.children.map((c) => c.userData.chunk).filter(Boolean).sort() : [],
      innerMapsOwnRT: p.rt ? sb.api.meshes.some((m) => m.pane === p && m.mesh.children.some((c) => c.material && c.material.map === p.rt.texture)) : false,
    })),
    frames: sb.api.group() ? sb.api.group().children.length : 0,
    meshes: sb.api.meshes.length,
  });
  const newIdentity = (visited, death) => {
    const st = I.newIdentityState();
    st.visitedLife = [...visited];
    if (death) { st.hasDied = true; st.deathMoment = { realm: death, x: 40.5, y: 21, z: 40.5, ts: 1 }; }
    return st;
  };
  const VISITED = ["nova", "ashfall", "logos"]; // three plain panes + the golden one = 4 panes
  const N = VISITED.length + 1;

  // --- PIN-168L-1/2/3: the crossing into the Workshop, then the settle ---
  const W = sandbox(newIdentity(VISITED, "ashfall"));
  const crossFrame = W.frame(() => { W.state.realm = "workshop"; W.api.identityEnterRealm("workshop"); });
  const framesHungAtArrival = W.api.group() ? W.api.group().children.length : 0;
  const perFrame = [crossFrame];
  let settledAt = -1;
  for (let f = 1; f <= 20 * N + 20; f++) {
    perFrame.push(W.frame());
    if (settledAt < 0 && W.api.queueLen() === 0 && W.api.panes.length === N) settledAt = f;
  }
  const atRest = []; for (let f = 0; f < 10; f++) atRest.push(W.frame());
  pin("PIN-168L-1: the crossing frame into the Workshop builds NO pane work — zero pane destinations resolved, zero destination neighbourhood raises, zero scroll raises, zero chunk gens, zero chunk meshes, zero pane assemblies, zero pane renders — while every frame of the arc already hangs",
    crossFrame.dest === 0 && crossFrame.neigh === 0 && crossFrame.scroll === 0 && crossFrame.gen === 0 && crossFrame.mesh === 0 && crossFrame.assemble === 0 && crossFrame.paneRender === 0 && framesHungAtArrival === N,
    JSON.stringify({ crossFrame, framesHungAtArrival, N }));
  const worst = perFrame.reduce((m, d) => ({ scroll: Math.max(m.scroll, d.scroll), gen: Math.max(m.gen, d.gen), mesh: Math.max(m.mesh, d.mesh), assemble: Math.max(m.assemble, d.assemble) }), { scroll: 0, gen: 0, mesh: 0, assemble: 0 });
  pin("PIN-168L-2: the bound — no frame of the arrival, the crossing frame included, raises more than ONE scroll, generates or meshes more than ONE chunk, or assembles more than ONE pane",
    worst.scroll <= 1 && worst.gen <= 1 && worst.mesh <= 1 && worst.assemble <= 1, JSON.stringify({ worst, frames: perFrame.length }));
  const room = roomOf(W);
  const expectChunks = (cx, cz, r) => { const o = []; for (let dx = -1; dx <= 1; dx++) for (let dz = -1; dz <= 1; dz++) o.push(`${r}:${cx + dx},${cz + dz}`); return o.sort(); };
  const want = [...VISITED.map((r) => ({ realmId: r, golden: false, chunks: expectChunks(0, 0, r) })),
    { realmId: "ashfall", golden: true, chunks: expectChunks(2, 2, "ashfall") }];
  const roomWhole = room.panes.length === N && room.frames === N && room.meshes === N &&
    room.panes.every((p, i) => p.realmId === want[i].realmId && p.golden === want[i].golden && p.held === want[i].golden &&
      p.live && p.rendered && p.innerMapsOwnRT && JSON.stringify(p.chunks) === JSON.stringify(want[i].chunks));
  const restQuiet = atRest.every((d) => d.gen === 0 && d.mesh === 0 && d.assemble === 0 && d.paneRender <= 1);
  const totalBuilt = perFrame.reduce((s, d) => s + d.mesh, 0);
  pin("PIN-168L-3 (GUARD): the deferred work completes — the room settles whole: every listed pane live, rendered, in list order, each far scene exactly the 3x3 chunks around its own destination (the golden pane at its death spot), each frame carrying its inner pane on its own render target; no chunk built twice; and at rest only the shipped one-pane refresh runs",
    settledAt > 0 && roomWhole && restQuiet && totalBuilt === 9 * N,
    JSON.stringify({ settledAt, totalBuilt, restQuiet, room }));

  // --- PIN-168L-4: the control — a non-Workshop arrival is untouched ---
  const K = sandbox(newIdentity(VISITED, "ashfall"));
  const kCross = K.frame(() => { K.state.realm = "logos"; K.api.identityEnterRealm("logos"); });
  let kAfter = { dest: 0, neigh: 0, scroll: 0, gen: 0, mesh: 0, assemble: 0, paneRender: 0 };
  for (let f = 0; f < 30; f++) { const d = K.frame(); for (const k in kAfter) kAfter[k] += d[k]; }
  pin("PIN-168L-4 (GUARD, control portal): a crossing into another realm (Logos Prime) does no viewport work — none in its crossing frame, none in the 30 frames after, nothing queued, no pane hung",
    Object.values(kCross).every((v) => v === 0) && Object.values(kAfter).every((v) => v === 0) &&
      K.api.queueLen() === 0 && K.api.panes.length === 0,
    JSON.stringify({ kCross, kAfter, queued: K.api.queueLen() }));

  // --- PIN-168L-5: leaving mid-build leaves nothing behind ---
  const L = sandbox(newIdentity(VISITED, "ashfall"));
  L.frame(() => { L.state.realm = "workshop"; L.api.identityEnterRealm("workshop"); });
  for (let f = 0; f < 14; f++) L.frame(); // partway: some chunk meshes built, no pane assembled yet
  const builtBeforeLeave = L.chunkGroups.length;
  const leave = L.frame(() => { L.state.realm = "nova"; L.api.identityLeaveWorkshop("nova"); });
  let lAfter = { dest: 0, neigh: 0, scroll: 0, gen: 0, mesh: 0, assemble: 0, paneRender: 0 };
  for (let f = 0; f < 20 * N + 10; f++) { const d = L.frame(); for (const k in lAfter) lAfter[k] += d[k]; }
  const leaked = L.chunkGroups.filter((grp) => grp.children.some((m) => !m.geometry.disposedAt)).length;
  pin("PIN-168L-5 (GUARD): leaving the Workshop mid-build stops the build — no chunk, assembly or pane render on any later frame, no pane or frame left hanging, nothing queued, and every chunk mesh built before leaving is released",
    Object.values(lAfter).every((v) => v === 0) && L.api.queueLen() === 0 && L.api.panes.length === 0 &&
      (!L.api.group() || L.api.group().children.length === 0) && builtBeforeLeave > 0 && leaked === 0,
    JSON.stringify({ leave, lAfter, builtBeforeLeave, leaked, panes: L.api.panes.length }));

  return { pins, room };
}
