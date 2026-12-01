#!/usr/bin/env python3
# EE 1608 — THE MOSS (monster stream) — asserted edits to demo127.
# Every replacement asserts its exact occurrence count; any mismatch aborts.
import sys

TREE = sys.argv[1] if len(sys.argv) > 1 else "."
fails = []

def load(name):
    with open(f"{TREE}/{name}", encoding="utf8") as f:
        return f.read()

def save(name, text):
    with open(f"{TREE}/{name}", "w", encoding="utf8") as f:
        f.write(text)

def rep(text, old, new, count, label):
    n = text.count(old)
    if n != count:
        fails.append(f"{label}: expected {count} occurrence(s), found {n} :: {old[:90]!r}")
        return text
    print(f"ok {label} (x{count})")
    return text.replace(old, new)

def insert_after_line(text, pred, new_lines, label):
    lines = text.split("\n")
    idx = [i for i, ln in enumerate(lines) if pred(ln)]
    if len(idx) != 1:
        fails.append(f"{label}: expected 1 matching line, found {len(idx)}")
        return text
    lines[idx[0]+1:idx[0]+1] = new_lines
    print(f"ok {label}")
    return "\n".join(lines)

def insert_before_line(text, pred, new_lines, label):
    lines = text.split("\n")
    idx = [i for i, ln in enumerate(lines) if pred(ln)]
    if len(idx) != 1:
        fails.append(f"{label}: expected 1 matching line, found {len(idx)}")
        return text
    lines[idx[0]:idx[0]] = new_lines
    print(f"ok {label}")
    return "\n".join(lines)

# ================= world.js =================
w = load("world.js")

# W1 fight stage ticks — moss after mesa
w = insert_after_line(w, lambda ln: ln.startswith("  mesa: [8, 18],"),
    ["  moss: [9, 20], // THE MOSS: Spreading at 9, Smothering at 20 \u2014 no new tick value: the bloom's lush-slow first tick at the planted second deepening; a moss thing kindles slowly under the shade"],
    "W1 FIGHT_STAGE_TICKS moss [9,20]")
# W2 stage names
w = insert_after_line(w, lambda ln: ln.startswith('  mesa: ["Sanded", "Stepped", "Tabled"],'),
    ['  moss: ["Creeping", "Spreading", "Smothering"],'],
    "W2 FIGHT_STAGE_NAMES moss")
# W3 actions
w = insert_after_line(w, lambda ln: ln.startswith('  mesa: ["guard", "lunge", "spit"], // THE MESA:'),
    ['  moss: ["lunge", "guard", "spit"], // THE MOSS: lunge first, guard second, spit last \u2014 the withe\'s cycle reused (the brace-free space is exhausted; reuse is the cast\'s own precedent); its identity is its posting and its texture, not its cycle; all three verbs already exist'],
    "W3 MONSTER_ACTIONS moss [lunge,guard,spit]")
# W4 base ticks
w = rep(w, "pillar: 6, mesa: 6 };", "pillar: 6, mesa: 6, moss: 6 };", 1, "W4 FIGHT_ACTION_BASE_TICKS moss 6")
# W5 shared kind lists (tick hysteresis/engage/disengage, reaper, armLoginGuard, _realmSurfaceCount, scar outer)
w = rep(w, 'm.kind === "pillar" || m.kind === "mesa")',
        'm.kind === "pillar" || m.kind === "mesa" || m.kind === "moss")', 7,
        "W5 shared kind lists gain moss (expect 7)")
# W6 hp chain — 3 beside thicket
w = rep(w, 'kind === "thicket" ? 3 : kind === "withe" ? 3',
        'kind === "thicket" ? 3 : kind === "moss" ? 3 : kind === "withe" ? 3', 1, "W6 hp chain moss 3")
# W7 role chain — stalker only, after mesa
w = insert_after_line(w, lambda ln: ': kind === "mesa" ? "hunter" // THE MESA:' in ln,
    ['        : kind === "moss" ? "stalker" // THE MOSS: always a stalker, never a hunter \u2014 it runs to where the fox is going and posts itself in the moss on his line, in plain texture'],
    "W7 role chain moss stalker")
# W8 riseKind — new elven/moss branch BEFORE the thicket branch
w = insert_before_line(w, lambda ln: ': realmId === "elven" && thicketRises(r.seed, sx, sy)' in ln,
    ['            : realmId === "elven" && mossRises(r.seed, sx, sy)',
     '            ? "moss" // THE MOSS: an Elven Path scroll that would rise a surface thing rises a moss instead when its hash says so (one in four \u2014 see mossRises); placed BEFORE the thicket branch, so in Elven the thicket\'s effective rise is 3/16 and the surface fallback 9/16 \u2014 every other realm\'s chain is untouched'],
    "W8 riseKind moss branch before thicket")
# W9 mossRises after mesaRises (before BRUSHES)
w = rep(w, "export const BRUSHES = [",
"""// THE MOSS: whether an Elven Path scroll rises a moss instead
// of a surface thing \u2014 one in four, hashed on the scroll's own
// identity, exactly the huskRises idiom.
export function mossRises(seed, sx, sy) {
  return kernels.hash(`${seed}|moss|${sx},${sy}`) % 4 === 0;
}

export const BRUSHES = [""", 1, "W9 mossRises fn")
# W10 guard-log name ternary
w = rep(w, 'm.kind === "mesa" ? "mesa" : "dark thing"} braces',
        'm.kind === "mesa" ? "mesa" : m.kind === "moss" ? "moss" : "dark thing"} braces', 1, "W10 guard log name")
# W11 strike-log name ternary
w = rep(w, 'm.kind === "mesa" ? "mesa" : "dark thing"} is struck and holds',
        'm.kind === "mesa" ? "mesa" : m.kind === "moss" ? "moss" : "dark thing"} is struck and holds', 1, "W11 strike log name")
# W12 morph-log name ternary
w = rep(w, 'm.kind === "mesa" ? "mesa" : "dark thing"} morphs',
        'm.kind === "mesa" ? "mesa" : m.kind === "moss" ? "moss" : "dark thing"} morphs', 1, "W12 morph log name")
# W13 scar inner name ternary (names the native realm line)
w = rep(w, 'm.kind === "mesa" ? "mesa" : "flicker"}',
        'm.kind === "mesa" ? "mesa" : m.kind === "moss" ? "moss" : "flicker"}', 1, "W13 scar inner name")
save("world.js", w)

# ================= game3.js =================
g = load("game3.js")

# G1 monsterHurt — moss branch after mesa (tone 122 / noise 640 highpass)
g = rep(g, 'freq: 560, type: "highpass" });\n    } else if (kind === "undercut") {',
'''freq: 560, type: "highpass" });
    } else if (kind === "moss") {
      // THE MOSS: a soft mat-tear \u2014 damp moss parting as the mat breaks.
      this.tone(122, { type: "sawtooth", peak: 0.18, decay: 0.2, slide: -48 });
      this.noise({ peak: 0.22, decay: 0.2, freq: 640, type: "highpass" });
    } else if (kind === "undercut") {''', 1, "G1 monsterHurt moss 122/640hp")
# G2/G3 monsterMorph ternaries — tone 124 / noise 440 lowpass (chain is lowpass at call site)
g = rep(g, 'kind === "mesa" ? 136 : kind === "withe" ? 128',
        'kind === "mesa" ? 136 : kind === "moss" ? 124 : kind === "withe" ? 128', 1, "G2 morph tone moss 124")
g = rep(g, 'kind === "mesa" ? 550 : kind === "withe" ? 520',
        'kind === "mesa" ? 550 : kind === "moss" ? 440 : kind === "withe" ? 520', 1, "G3 morph noise moss 440")
# G4/G5 eye ternary — color 0x7fae5a / intensity 1.25
g = rep(g, 'kind === "mesa" ? 0xd9a441 : kind === "reach"',
        'kind === "mesa" ? 0xd9a441 : kind === "moss" ? 0x7fae5a : kind === "reach"', 1, "G4 eye color moss 0x7fae5a")
g = rep(g, 'kind === "mesa" ? 1.4 : kind === "reach" ? 1.35',
        'kind === "mesa" ? 1.4 : kind === "moss" ? 1.25 : kind === "reach" ? 1.35', 1, "G5 eye intensity moss 1.25")
# G6 mesh branch after mesa
MOSS_MESH = '''  if (kind === "moss") {
    // THE MOSS: a dark-thing body drawn low and wide like a mat
    // \u2014 a broken cap of moss slabs across the crown in the
    // realm's own greens, so at a distance it reads as one more
    // moss patch of the Elven dressing until it moves; the shared
    // eye pair sits low at the mat's front edge. Patterned on the
    // thicket branch (the same realm family). NO PointLight of
    // its own \u2014 the husk owns the low light.
    dark.color.set(0x0d150b);
    body.scale.set(1.15, 0.5, 1.15);
    body.position.y = 0.5;
    const capShades = [0x4a6a34, 0x5a7a3e, 0x3c5a2a, 0x6a8a48];
    const capSpots = [[-0.3, -0.28], [0.3, -0.26], [-0.27, 0.29], [0.29, 0.27]];
    capShades.forEach((shade, i) => {
      const slabMat = mat(shade, 0x14200c, 0.3);
      const slab = new THREE.Mesh(new THREE.BoxGeometry(0.34, 0.1, 0.34), slabMat);
      slab.position.set(capSpots[i][0], 0.78 + (i % 2) * 0.03, capSpots[i][1]);
      g.add(slab);
    });
  }
'''
g = rep(g, "    });\n  }\n  // EE 1023 (item 3): each material's true colors",
        "    });\n  }\n" + MOSS_MESH + "  // EE 1023 (item 3): each material's true colors", 1, "G6 mesh moss branch")
# G7 MONSTER_INTROS entry after mesa
g = insert_after_line(g, lambda ln: ln.startswith('  mesa: { name: "THE MESA"'),
    ['  moss: { name: "THE MOSS", epithet: "a glimmer that learned the elven shade \u2014 it does not chase you, it creeps to the moss on the way you are going and lies there; break your line so its post is worthless, and strike on the spit beat, never on its opening guard" },'],
    "G7 MONSTER_INTROS moss")
# G8 introKindKey after mesa
g = insert_after_line(g, lambda ln: ln.startswith('  if (kind === "mesa") return "mesa";'),
    ['  if (kind === "moss") return "moss"; // THE MOSS: its intro card fires under its own name'],
    "G8 introKindKey moss")
# G9 rift-carry view lists (2 sites)
g = rep(g, '&& m.kind !== "pillar" && m.kind !== "mesa") || m.realmId !== state.realm) continue;',
        '&& m.kind !== "pillar" && m.kind !== "mesa" && m.kind !== "moss") || m.realmId !== state.realm) continue;', 2,
        "G9 rift-carry view lists gain moss (expect 2)")
save("game3.js", g)

# ================= test3.mjs =================
t = load("test3.mjs")
t = rep(t, "pillarRises, mesaRises, FLICKER_BURST_TICKS",
        "pillarRises, mesaRises, mossRises, FLICKER_BURST_TICKS", 1, "T1 import mossRises")
save("test3.mjs", t)

if fails:
    print("\nABORT — failed assertions:")
    for f in fails:
        print("  FAIL", f)
    sys.exit(1)
print("\nALL EDITS APPLIED")
