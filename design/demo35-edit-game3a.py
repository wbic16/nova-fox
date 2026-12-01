#!/usr/bin/env python3
import pathlib
p = pathlib.Path.home() / "nf-env/areas/demo35/engine/integration/game3.js"
t = p.read_text(encoding="utf-8")

def sub(old, new, n=1):
    global t
    assert t.count(old) == n, f"count {t.count(old)} != {n} for: {old[:80]!r}"
    t = t.replace(old, new)

# --- A1) the shared heart drawing, before makeAtlas -------------------
sub(
"""function makeAtlas() {""",
"""// ---------- the Heart's drawing (EE 1037, item 1) ----------------------
// Will, on the shipped Deep Stone: "the heart was a diamond?" His own
// hearts — the only ones this drawing may come from — are the Devotari
// seal's plain \\u2665 at the point of "WE ARE", the rose neon outline of
// exo-dreams' access-granted, and the braided golden heart of its
// declaration: strands of light, never a cut stone. So the Nova Heart
// is drawn ONCE, here, as braided light — two lobes, a centre notch, a
// point; gold strands (declaration: #f9dd74 over #cc964d over #a46e3f)
// twisting inside the one rose rim (access-granted: #a14a56) over a
// wash of the declaration's deep teal — and every surface that shows
// the Heart (the Deep Stone's tile, the heart floating at the stone,
// the Shadow's chest) draws from this one canvas, so it reads as the
// same Heart in the sprite view and the 3D view alike.
function heartPath(g, cx, cy, s) {
  g.beginPath();
  g.moveTo(cx, cy + 0.38 * s);
  g.bezierCurveTo(cx - 0.62 * s, cy + 0.02 * s, cx - 0.50 * s, cy - 0.42 * s, cx, cy - 0.16 * s);
  g.bezierCurveTo(cx + 0.50 * s, cy - 0.42 * s, cx + 0.62 * s, cy + 0.02 * s, cx, cy + 0.38 * s);
  g.closePath();
}
let _heartCanvas = null;
function heartCanvas() {
  if (_heartCanvas) return _heartCanvas;
  const S = 128, cv = document.createElement("canvas");
  cv.width = S; cv.height = S;
  const g = cv.getContext("2d");
  const cx = S / 2, cy = S / 2, s = S * 0.86;
  // The declaration's ground, inside the heart only: deep teal glass.
  heartPath(g, cx, cy, s);
  const grad = g.createLinearGradient(0, cy - s / 2, 0, cy + s / 2);
  grad.addColorStop(0, "rgba(51,106,120,0.55)");
  grad.addColorStop(1, "rgba(5,12,19,0.55)");
  g.fillStyle = grad; g.fill();
  // The braid: the same path stroked strand over strand, each pass
  // nudged around the centre, as roots twist — outer rose rim first
  // (drawn a breath larger, so it rims), then the golds dark to light.
  const strands = [
    { c: "#a14a56", w: 0.052, k: 1.045, dx: 0, dy: 0 },
    { c: "#a46e3f", w: 0.075, k: 1.0, dx: -0.012, dy: 0.008 },
    { c: "#cc964d", w: 0.070, k: 1.0, dx: 0.012, dy: -0.006 },
    { c: "#f9dd74", w: 0.052, k: 1.0, dx: 0, dy: 0.012 },
    { c: "#cc964d", w: 0.040, k: 0.985, dx: -0.008, dy: -0.012 },
  ];
  for (const st of strands) {
    heartPath(g, cx + st.dx * s, cy + st.dy * s, s * st.k);
    g.strokeStyle = st.c; g.lineWidth = st.w * s;
    g.lineJoin = "round"; g.stroke();
  }
  _heartCanvas = cv;
  return cv;
}
let _heartTex = null;
function heartTexture() {
  if (!_heartTex) {
    _heartTex = new THREE.CanvasTexture(heartCanvas());
    _heartTex.colorSpace = THREE.SRGBColorSpace;
  }
  return _heartTex;
}
// The shape test's evidence (probe, EE 1037): the alpha silhouette of
// the actual canvas the game draws from — per-row filled spans, plus
// counts of the gold and rose the strands lay down. A heart and a
// diamond have different arithmetic; the probe asserts the heart's.
function heartArtProfile() {
  const cv = heartCanvas(), g = cv.getContext("2d");
  const img = g.getImageData(0, 0, cv.width, cv.height).data;
  const rows = [];
  let gold = 0, rose = 0;
  for (let y = 0; y < cv.height; y += 2) {
    let lo = -1, hi = -1, mid = 0;
    for (let x = 0; x < cv.width; x++) {
      const i = (y * cv.width + x) * 4;
      if (img[i + 3] > 24) { if (lo < 0) lo = x; hi = x; if (x === (cv.width >> 1)) mid = 1; }
      const r = img[i], gg = img[i + 1], b = img[i + 2];
      if (img[i + 3] > 24 && r > 170 && gg > 120 && b < 110) gold++;
      if (img[i + 3] > 24 && r > 110 && r > gg + 30 && b > 50 && b < 130) rose++;
    }
    rows.push({ y, w: lo < 0 ? 0 : hi - lo + 1, mid });
  }
  return { w: cv.width, h: cv.height, rows, gold, rose };
}

function makeAtlas() {""")

# --- A2) the DEEPSTONE tile: the heart emblem on its setting -----------
sub(
"""  {
    const [ox, oy] = tile(TILE.DEEPSTONE, "#0033cc", ["#002a9e", "#0050ff"]);
    g.fillStyle = "#aef4ff";
    for (const [dx, dy] of [[8, 8], [22, 12], [14, 22], [26, 26], [6, 26]]) {
      g.fillRect(ox + dx, oy + dy, 3, 3);
    }
    studs(ox, oy, "#0050ff", "#001f6e");
  }""",
"""  {
    // EE 1037 (item 1): the Deep Stone IS a piece of the Nova Heart,
    // and its faces now say so — the shared heart drawing stands on
    // the stone as an emblem of braided light. The stone is the
    // Heart's setting, not its shape: near-black blue ground (the
    // soul-print's #050c13 register, declaration teal flecks), the
    // heart drawn over it whole. The old blue-gem read — sparkles
    // and studs, a diamond to the fox who came for a heart — is gone.
    const [ox, oy] = tile(TILE.DEEPSTONE, "#050c13", ["#12373b", "#215d77"]);
    g.fillStyle = "rgba(161,74,86,0.28)";
    g.fillRect(ox + 5, oy + 5, TILE_PX - 10, TILE_PX - 10);
    g.drawImage(heartCanvas(), ox + 2, oy + 2, TILE_PX - 4, TILE_PX - 4);
  }""")

# --- A3) guardian mesh: tag the eye material, add the chest heart ------
sub(
"""  const eyeMat = mat(0x140a00,
    kind === "guardian" ? 0xff9500 : kind === "wisp" ? 0xbfe8ff : 0xff7a00, 2.4);""",
"""  const eyeMat = mat(0x140a00,
    kind === "guardian" ? 0xff9500 : kind === "wisp" ? 0xbfe8ff : 0xff7a00, 2.4);
  if (kind === "guardian") eyeMat.userData.isEye = true;""")

sub(
"""  if (kind === "guardian") g.scale.setScalar(1.7);""",
"""  if (kind === "guardian") {
    g.scale.setScalar(1.7);
    // EE 1037 (items 1+3): the Shadow bears the Heart at its chest —
    // the same shared canvas as the Deep Stone's emblem, worn where
    // the devotari figures carry their light. Its brightness is the
    // fight's tell (syncGuardianHeart): shuttered and dim, flaring
    // full in the exposure. Canon: the Heart is its weak point.
    const heart = new THREE.Mesh(
      new THREE.PlaneGeometry(0.66, 0.66),
      new THREE.MeshBasicMaterial({ map: heartTexture(), transparent: true,
        opacity: 0.16, depthWrite: false }));
    heart.position.set(0.56, 1.12, 0);
    heart.rotation.y = Math.PI / 2;
    g.add(heart);
    g.userData.heartMesh = heart;
  }""")

# --- A4) per-frame guardian heart + telegraph pose ---------------------
sub(
"""      const s = (m.kind === "guardian" ? 1.7 : 1) * (1 + Math.sin(now / 260) * 0.05);
      mesh.scale.setScalar(s);""",
"""      const s = (m.kind === "guardian" ? 1.7 : 1) * (1 + Math.sin(now / 260) * 0.05);
      mesh.scale.setScalar(s);
      if (m.kind === "guardian") syncGuardianHeart(m, mesh, now);""")

# --- A5) syncGuardianHeart + the floating heart at the stone -----------
sub(
"""function monsterWorldPos(m) {""",
"""// EE 1037 (items 1+3): the Shadow's chest-Heart, rendered per frame.
// Shuttered, it is a glimmer (0.16) — under Fox Vision it stands at
// a readable 0.55, a dim outline of strands: "your vision alone can
// fix it." In the telegraph it gathers (0.9, and the body rears —
// a lift and a swell the fox can read across the hall); in the
// exposure it flares full and breathes. The eyes flare with the
// telegraph: the tell is the whole body, not a UI marker.
function syncGuardianHeart(m, mesh, now) {
  const heart = mesh.userData.heartMesh;
  if (!heart) return;
  const st = m.boss ? m.boss.state : "guard";
  let target = 0.16, hs = 1;
  if (st === "exposed") { target = 1; hs = 1.12 + Math.sin(now / 170) * 0.09; }
  else if (st === "telegraph") target = 0.9;
  else if (st === "rush") target = 0.85;
  else if (st === "wind") target = 0.7;
  else if (visionReveals(m)) target = 0.55;
  const mt = heart.material;
  mt.opacity += (target - mt.opacity) * 0.35;
  heart.scale.setScalar(hs);
  if (st === "telegraph") {
    mesh.position.y += 0.22; // the rear: it rises on its legs to fall
    mesh.scale.multiplyScalar(1.07);
    for (const mtx of mesh.userData.mats) {
      if (mtx.userData.isEye) mtx.emissiveIntensity = (mtx.userData.baseEI ?? 1) * 2.2;
    }
  }
}

// EE 1037 (item 1): the Heart at the Deep Stone — a sprite of the
// shared drawing, floating over the pedestal as the heart floats in
// access-granted, breathing on the Drectorize pulse (brighten,
// settle; ~4 s). Claimed, it dims to an ember: the piece is taken,
// the place remembers. Built once, in the Hall's own register.
let stoneHeart = null;
function buildStoneHeart() {
  if (stoneHeart) return;
  const sp = new THREE.Sprite(new THREE.SpriteMaterial({
    map: heartTexture(), transparent: true, opacity: 0.95, depthWrite: false }));
  sp.position.set(DUNGEON.deepStone.x + 0.5, DUNGEON.deepStone.y + 1.7, DUNGEON.deepStone.z + 0.5);
  sp.scale.setScalar(1.15);
  scene.add(sp);
  stoneHeart = sp;
}
function stepStoneHeart(now) {
  buildStoneHeart();
  if (!stoneHeart) return;
  const pulse = 0.5 + 0.5 * Math.sin(now / 640); // ~4 s breathing period
  const claimed = sub.questDone;
  stoneHeart.material.opacity = claimed ? 0.22 : 0.78 + pulse * 0.22;
  stoneHeart.scale.setScalar((claimed ? 0.8 : 1.15) * (1 + pulse * 0.06));
}

function monsterWorldPos(m) {""")

p.write_text(t, encoding="utf-8")
print("game3a edits applied (heart art, tile, guardian heart)")
