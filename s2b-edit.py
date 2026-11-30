#!/usr/bin/env python3
# s2b-edit.py — apply the S-2b leg-level gate edits in the s2bgate
# working tree (engine/integration). Fail-closed: every anchor must
# match exactly once or the script aborts before writing anything.
import sys
from pathlib import Path

D = Path.home() / "nf-env/areas/s2bgate/engine/integration"
EM = "\u2014"  # em dash, as the codebase writes it

def sub(text, old, new, label):
    n = text.count(old)
    if n != 1:
        print(f"ABORT {label}: anchor found {n} times (want 1)")
        sys.exit(1)
    return text.replace(old, new)

# ---------------- game3.js ----------------
g = (D / "game3.js").read_text(encoding="utf8")

helper = (
    "// S-2b (EE 1105): the gate stands at the LEG, not only at the\n"
    "// command. S-2 gated the rift-straight command in the runner,\n"
    "// but runall reaches these legs directly and veer/slope\n"
    "// carried no gate at all \u2014 so the check lives here, in the\n"
    "// legs themselves, on every path that walks the fox through a\n"
    "// rift: the three rift commands and runall's internal reach\n"
    "// alike. A refusal prints by name and returns before anything\n"
    "// moves \u2014 no rift opens, no step is taken, the fox stands\n"
    "// exactly where he stood. The read-only diagnostics never\n"
    "// call this; they stay open, as S-2 left them.\n"
    "function nfLegGate(name) {\n"
    "  if (gameToken()) return true;\n"
    "  nfPrint(`  REFUSED  ${name} runs only when you are signed in \u2014 it walks a rift in a shared world, so it stands behind the same login token that saves to the shared chart. Sign in, then run it again.`, \"fail\");\n"
    "  return false;\n"
    "}\n"
)
g = sub(g, "async function nfLegStraight() {\n",
        helper + "async function nfLegStraight() {\n"
        "  if (!nfLegGate(\"rift-straight\")) return \"notrun\";\n",
        "leg-straight")
g = sub(g, "async function nfLegVeer(deg) {\n",
        "async function nfLegVeer(deg) {\n"
        "  if (!nfLegGate(\"rift-veer\")) return \"notrun\";\n",
        "leg-veer")
g = sub(g, "async function nfLegSlope() {\n",
        "async function nfLegSlope() {\n"
        "  if (!nfLegGate(\"rift-slope\")) return \"notrun\";\n",
        "leg-slope")
g = sub(g, ", probe: true, run: (args) => nfLegVeer(",
        ", probe: true, gated: true, run: (args) => nfLegVeer(",
        "cmd-veer")
g = sub(g, ", probe: true, run: () => nfLegSlope() }",
        ", probe: true, gated: true, run: () => nfLegSlope() }",
        "cmd-slope")
g = sub(g, "  if (cmd.gated && !gameToken()) {",
        "  // S-2b (EE 1105): all three rift commands stand behind\n"
        "  // the token here, and each leg refuses again in itself\n"
        "  // (nfLegGate), so runall's internal reach \u2014 which never\n"
        "  // comes through this runner \u2014 meets the same refusal.\n"
        "  if (cmd.gated && !gameToken()) {",
        "runner-comment")
# Generalize the runner refusal to name the command actually run:
lines = g.split("\n")
hits = [i for i, ln in enumerate(lines) if "REFUSED  rift-straight runs only" in ln]
if len(hits) != 1:
    print(f"ABORT runner-refusal: found {len(hits)} lines (want 1)")
    sys.exit(1)
lines[hits[0]] = (
    "    nfPrint(`  REFUSED  ${name.toLowerCase()} runs only when you are signed in "
    "\u2014 it walks a rift in a shared world, so it stands behind the same login token "
    "that saves to the shared chart. Sign in, then run it again.`, \"fail\");"
)
g = "\n".join(lines)
(D / "game3.js").write_text(g, encoding="utf8")
print("game3.js edited")

# ---------------- test3.mjs ----------------
t = (D / "test3.mjs").read_text(encoding="utf8")
tl = t.split("\n")

def find_line(lines, needle, label):
    hits = [i for i, ln in enumerate(lines) if needle in ln]
    if len(hits) != 1:
        print(f"ABORT {label}: needle found {len(hits)} times (want 1)")
        sys.exit(1)
    return hits[0]

i1 = find_line(tl, 'check("S-2 gate: rift-straight is the one gated command",', "pin1")
i2 = find_line(tl, 'check("S-2 gate: the runner refuses a gated command', "pin2")
i3 = find_line(tl, 'check("S-2 gate: the refusal names', "pin3")
pin1 = [
    '  check("S-2b gate: the three rift commands are gated, and only they",',
    '    (game.match(/gated: true/g) || []).length === 3 &&',
    '    /"rift-straight": \\{[^}]*gated: true/.test(game) &&',
    '    /"rift-veer": \\{[^}]*gated: true/.test(game) &&',
    '    /"rift-slope": \\{[^}]*gated: true/.test(game));',
]
pin2 = [
    '  check("S-2 gate: the runner refuses a gated command when no login token stands",',
    '    game.includes("if (cmd.gated && !gameToken())") &&',
    '    game.includes("runs only when you are signed in"));',
]
tl = tl[:i1] + pin1 + tl[i2:]
i2 = find_line(tl, 'check("S-2 gate: the runner refuses a gated command', "pin2b")
i3 = find_line(tl, 'check("S-2 gate: the refusal names', "pin3b")
tl = tl[:i2] + pin2 + tl[i3:]

s2b_block = [
    "",
    "// =====================================================================",
    "// S-2b (EE 1105): the gate at the LEG level. S-2's command-level",
    "// gate covered the rift-straight command only; runall reaches",
    "// the legs internally and veer/slope carried no gate. Now each",
    "// leg refuses in itself, before its header, its rift, or any",
    "// step \u2014 so every path that walks the fox through a rift",
    "// (the three commands, runall's reach) meets the same refusal.",
    "// The behavior is exercised live by probe-s2b.mjs.",
    "{",
    '  console.log("\\n== console gate (S-2b): the legs refuse in themselves ==");',
    '  const game = readFileSync(new URL("./game3.js", import.meta.url), "utf8");',
    '  check("S-2b gate: the leg gate checks the same login token",',
    '    game.includes("function nfLegGate(name)") &&',
    '    game.includes("if (gameToken()) return true;"));',
    '  check("S-2b gate: the leg refusal names the leg and the shared chart\'s token",',
    '    game.includes("${name} runs only when you are signed in") &&',
    '    game.includes("the same login token that saves to the shared chart"));',
    '  check("S-2b gate: straight refuses in the leg, as its first act",',
    '    game.includes(\'async function nfLegStraight() {\\n  if (!nfLegGate("rift-straight")) return "notrun";\'));',
    '  check("S-2b gate: veer refuses in the leg, as its first act",',
    '    game.includes(\'async function nfLegVeer(deg) {\\n  if (!nfLegGate("rift-veer")) return "notrun";\'));',
    '  check("S-2b gate: slope refuses in the leg, as its first act",',
    '    game.includes(\'async function nfLegSlope() {\\n  if (!nfLegGate("rift-slope")) return "notrun";\'));',
    '  check("S-2b gate: runall reaches the legs through the same gated functions",',
    '    game.includes(\'results.push(["rift-straight", await nfLegStraight()])\') &&',
    '    game.includes(\'results.push(["rift-veer", await nfLegVeer(20)])\'));',
    "}",
]
iend = find_line(tl, "passed, ${fail} failed", "final-log")
tl = tl[:iend] + s2b_block + tl[iend:]
(D / "test3.mjs").write_text("\n".join(tl), encoding="utf8")
print("test3.mjs edited")

# ---------------- cdp_test3.mjs ----------------
c = (D / "cdp_test3.mjs").read_text(encoding="utf8")
seed = 'await evalJs("localStorage.setItem(\'nova-phox-token\', JSON.stringify(\'e2e-console-token\'))");'
drop = 'await evalJs("localStorage.removeItem(\'nova-phox-token\')");'
c = sub(c, '    const veerOut = await conRun("rift-veer");',
        "    // S-2b (EE 1105): the legs refuse in themselves now, so\n"
        "    // this section stands the token for each traversal leg\n"
        "    // it runs \u2014 the S-2 accommodation, extended from\n"
        "    // straight to veer, slope, and runall \u2014 and removes it\n"
        "    // again after each, so the sections below still meet\n"
        "    // the logged-out fox they assert.\n"
        f"    {seed}\n"
        '    const veerOut = await conRun("rift-veer");\n'
        f"    {drop}",
        "harness-veer")
c = sub(c, '    const slopeOut = await conRun("rift-slope");',
        f"    {seed}\n"
        '    const slopeOut = await conRun("rift-slope");\n'
        f"    {drop}",
        "harness-slope")
c = sub(c, '  const runallOut = await conRun("runall");',
        f"  {seed}\n"
        '  const runallOut = await conRun("runall");\n'
        f"  {drop}",
        "harness-runall")
(D / "cdp_test3.mjs").write_text(c, encoding="utf8")
print("cdp_test3.mjs edited")
print("ALL EDITS APPLIED")
