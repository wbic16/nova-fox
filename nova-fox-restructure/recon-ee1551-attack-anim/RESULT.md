# Recon — Nova Fox attack animation scale (EE 1551)

- **Item (Will, verbatim, EE 1532 playtest):** "attack animation too large - shrink it 50%"
- **Recon done:** EE 1551, read-only on aletheia-core `~/nf-repo` (wbic16/nova-fox@exo). No code changed, nothing built.
- **Tree examined:** `builds/demo99` — the EE 1532 shipped tree (`game3.js:23`: `const NF_SHIP_EE = "NF_SHIP_EE:1532";`, stamp commit `ffa651f`).
- **Head note / correction to the brief:** hub HEAD at recon time was `2bb1abd` (demo103), not `f3aaf6d` (demo102). demo100's game3.js does differ from demo99's (THE PILLAR monster additions), but **every swing-scale expression cited below is byte-identical in demo99, demo100, demo101, demo102 and demo103** (verified by grep in each tree; in demo100+ the swoosh lines sit at 11950–11951, the sword inner scale at 3902). So a fix written against demo99's lines applies unchanged in substance to current exo.

## 1. How the swing visual is sized — there are TWO visuals, not one

The swing is rendered in the animate/frame loop in `builds/demo99/game3.js`, dispatched by weapon. The sword does **not** use the arc; the arc does **not** size the sword.

### 1a. The arc ("swoosh") — bare paw and Star Lance

Construction, `game3.js:3880-3888` (in `initThree`, camera-attached):

```js
swoosh = new THREE.Mesh(
  new THREE.RingGeometry(0.32, 0.62, 20, 1, 0, Math.PI * 0.95),
  new THREE.MeshBasicMaterial({
    color: 0x9fe8ff, transparent: true, opacity: 0,
    side: THREE.DoubleSide, depthTest: false,
  }));
swoosh.position.set(0.18, -0.12, -0.7);
swoosh.visible = false;
camera.add(swoosh);
```

Per-frame sizing, `game3.js:11912-11918`:

```js
} else {
  if (swordView) swordView.visible = false;
  swoosh.visible = true;
  swoosh.rotation.z = -0.7 + state.swingT * 1.9;
  swoosh.material.opacity = 0.75 * (1 - state.swingT);
  const sc = (state.weapon === "lance" ? 1.5 : 1) * (state.swingCharged ? 1.35 : 1);
  swoosh.scale.setScalar(sc * (0.8 + state.swingT * 0.5));
}
```

So the arc's visual size = `RingGeometry(0.32, 0.62)` × `sc` × `(0.8 + swingT * 0.5)`, where the growth term runs 0.8 → 1.3 over the swing.

- **Bare paw** (`state.weapon` neither `"lance"` nor `"sword"`): `sc = 1` (×1.35 if charged). Peak outer radius = 0.62 × 1.3 = **0.806**.
- **Star Lance**: `sc = 1.5` — the EE 1531 / F-GAME-69 "1.5× swing scale" is exactly this literal at `game3.js:11917`, confirmed. Peak outer radius uncharged = 0.62 × 1.5 × 1.3 = **1.209**; charged = ×1.35 more.
- Trigger: `showSwing()` (`game3.js:6237-6239`, `state.swingT = 0`), called by `tryStrike` (`game3.js:6588`) and `tryShapeStrike` (`game3.js:6408`). Clock: `game3.js:11904`, `state.swingT = Math.min(1, state.swingT + dt / 0.26)` — a 0.26 s sweep.

### 1b. The held sword — Small Sword only

When `state.weapon === "sword"`, the arc stands down and a sword view-model shows instead, `game3.js:11905-11911`:

```js
if (state.weapon === "sword" && swordView) {
  swoosh.visible = false;
  swordView.visible = true;
  const t = state.swingT, lift = Math.sin(t * Math.PI);
  swordView.rotation.z = -0.6 - lift * 1.05;
  swordView.rotation.x = 0.6 - t * 0.8;
  swordView.position.y = -0.46 + lift * 0.2;
}
```

This branch animates **rotation and position only — never scale**. The sword view-model's size is set once at construction, `game3.js:3891-3899`:

```js
swordView = new THREE.Group();
{
  const inner = new THREE.Group();
  buildSwordInto(inner, (color) => new THREE.MeshLambertMaterial({ ... }));
  inner.position.y = -0.45;
  inner.scale.setScalar(0.55);
  swordView.add(inner);
}
```

with `swordView.position.set(0.44, -0.46, -0.8)` at `game3.js:3905`. The underlying geometry is `buildSwordInto` (`game3.js:5240-5258`: blade `BoxGeometry(0.07, 0.8, 0.17)` at y 1.02, tip cone at y 1.53, guard, grip) — **shared with the world-standing sword item** (second caller at `game3.js:5277`, in `buildItemMesh`).

There is **no Lance view-model**: the Lance's swing visual is the swoosh arc at 1.5× (§1a). No other JS in the tree renders a swing — a tree-wide grep for `swoosh|swingT|showSwing` over `*.js`/`*.html` hits only `game3.js` and its built copy in `index.html` (same expressions at `index.html:77129-77130`; `index.html` is the built bundle, regenerated from source by the build — not a second source to edit).

### Prior facts verified

`builds/demo99/world.js:679-691` (`ITEM_DEFS`): sword `range: 5.2, damage: 1` (line 682); lance `range: 7.5, damage: 2` (line 688). Bare-paw range is the fallback `4.4` at `game3.js:6562` (`strikeTarget`). All confirmed as briefed.

## 2. Shared vs per-weapon; what else scales with it; what must not change

- **Not one shared term.** Two independent sizing sites: (i) the per-frame `sc` expression at `game3.js:11917-11918` (bare paw + Lance, with the Lance's 1.5× and the charged 1.35× folded in), and (ii) the one-time `inner.scale.setScalar(0.55)` at `game3.js:3898` (sword only). Halving only one site leaves the other weapon class at full size.
- **What changes if the swoosh scale halves:** only the arc mesh's rendered size. `swoosh.scale` is read nowhere else; the mesh is camera-attached, `depthTest: false`, cosmetic — it participates in no raycast or hit test. Its position (0.18, −0.12, −0.7), rotation sweep, opacity fade, and the 0.26 s clock are separate expressions and do not move.
- **What changes if the sword inner scale halves:** only the held sword's rendered size. Its swing path (rotation/position at `game3.js:11909-11911`) is unchanged.
- **Nothing else scales with either term:** there is no swing trail and no camera shake anywhere in `game3.js` (grep for `shake` = 0 hits; `trail` hits are the unrelated loading-trail feed). The hit flash is independent: `flashStrikeTell()` (`game3.js:5853-5863`) drives the DOM `#hitmark` element's opacity, and the monster red burn (`monsterHitAt`) and `damagePopup` are likewise DOM/mesh-state, uncoupled from `sc`.
- **Must NOT change (combat feel / mechanics, all independent of the two sizing sites):**
  - Damage/range: `ITEM_DEFS` in `world.js:682,688` (5.2/1, 7.5/2) and the bare-paw fallback range 4.4 at `game3.js:6562`.
  - Hit detection: `strikeTarget()` (`game3.js:6559-6579`) — range + facing-cone (`closest.distanceTo(center) < 1.3`); it never reads the swoosh or swordView scale.
  - Timing: the 0.26 s sweep (`game3.js:11904`); strike gating/cooldowns live outside the visual block.
  - The world-standing item meshes: do **not** shrink `buildSwordInto`'s geometry or `buildItemMesh`'s Lance construction (`game3.js:5260-5277`) — those are the pickups standing in the world, not the swing animation. The view-model-only lever for the sword is the `0.55` at line 3898.

## 3. Unit-test pin (test3.mjs)

**No pin on swing scale exists.** `grep -c "swoosh" builds/demo99/test3.mjs` = **0**. Nothing in test3.mjs references `swoosh.scale`, the `1.5` Lance factor, the charged `1.35`, the growth term, or the sword's `0.55`. The nearest pins are presence/relationship checks only:

- `test3.mjs:3413-3415` — "the sword equips: …" checks only that `g.includes("function buildSwordInto(") && g.includes("swordView")` (existence, not size).
- `test3.mjs:3290-3292` — "the Small Sword is a weapon between bare paw and Star Lance": `ITEM_DEFS.sword.range > 4.4 && ITEM_DEFS.sword.range < ITEM_DEFS.lance.range && ITEM_DEFS.sword.damage >= 1` (ranges, not visual scale).

A later build that changes the two sizing sites will not trip any existing test — and should add a pin for the new values, since none guards them today.

## 4. Smallest correct change for exactly 0.5× EE 1532 size, all weapons (diff sketch — NOT applied)

Two one-line edits in `builds/demo99/game3.js` (source; the build regenerates `index.html` / `_built_module3.mjs`):

```diff
@@ initThree, sword view-model construction (line 3898)
-    inner.scale.setScalar(0.55);
+    inner.scale.setScalar(0.275);
@@ animate, swoosh branch (line 11918)
-        swoosh.scale.setScalar(sc * (0.8 + state.swingT * 0.5));
+        swoosh.scale.setScalar(0.5 * sc * (0.8 + state.swingT * 0.5));
```

Why this is exactly 0.5× for every weapon:

- Bare paw: scale factor 0.8→1.3 becomes 0.4→0.65 (peak outer radius 0.806 → 0.403).
- Star Lance: `sc` still carries its 1.5× relative advantage (and charged strikes their 1.35×), all halved absolutely (peak 1.209 → 0.605).
- Small Sword: view-model linear size 0.55 → 0.275 of the shared sword geometry; the world-standing sword is untouched because the change is on the view-model's `inner` group only.
- Relative relationships (Lance arc bigger than bare paw, charged bigger than uncharged, arc grows during the swing, sword sweep path) are all preserved; damage, range, hit detection, timing, hit flash, and popups are untouched, per §2.

Rejected alternatives, for the record: halving `RingGeometry(0.32, 0.62)` alone would miss the sword entirely; editing `buildSwordInto` geometry would wrongly shrink the world item too; folding 0.5 into `sc` at line 11917 instead of line 11918 is equivalent for the arc but the line-11918 form keeps `sc`'s documented meaning (weapon/charged multiplier) intact.
