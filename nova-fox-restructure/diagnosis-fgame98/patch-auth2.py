#!/usr/bin/env python3
# F-GAME-98 addendum, re-pin pass (EE 1631): four pins asserted the
# exact strings the fix legitimately changed. Each re-pin preserves
# its pin's intent and names the change. Exact anchors; fail loud.
import sys
from pathlib import Path

T = Path.home() / "nf-wt-fgame98" / "builds" / "demo140" / "test3.mjs"
text = T.read_text()
edits = [
    # 1. touch pin: TOUCH_UI's string now ends with the card.
    ("""    game.includes('#audio-panel, #ideas, #crafting";')); // EE ~1395: the crafting panel joins TOUCH_UI's exempt class, like #ideas""",
     """    game.includes('#audio-panel, #ideas, #crafting, #authprompt";')); // EE ~1395: the crafting panel joins TOUCH_UI's exempt class, like #ideas; F-GAME-98 (EE 1631): the sign-in card joins the same class""",
     "touch pin"),
    # 2. A2 move pin: the dismissal line's new guarded shape.
    ("""  check("A2 move: the splash keydown falls through -- the same press still counts",
    kdA2.includes("if (state.splash) dismissSplash();") &&""",
     """  check("A2 move: the splash keydown falls through -- the same press still counts (F-GAME-98: the dismissal spares keys aimed at the sign-in card, inline, no return)",
    kdA2.includes('if (state.splash && !(e.target && e.target.closest && e.target.closest("#authprompt"))) dismissSplash();') &&""",
     "A2 move pin"),
    # 3. F-GROK-11 pin: locate the dismissal by its new prefix.
    ("""    kdG7.indexOf("sfx.unlock();") < kdG7.indexOf("if (state.splash) dismissSplash();"));""",
     """    kdG7.indexOf("sfx.unlock();") < kdG7.indexOf('if (state.splash && !(e.target')); // F-GAME-98: the dismissal line carries the sign-in-card guard""",
     "F-GROK-11 pin"),
    # 4. the new mousedown pin: the first mouseup listener in the
    # file precedes the mousedown listener; search from the start.
    ("""  const md98 = g98.slice(g98.indexOf('document.addEventListener("mousedown"'),
    g98.indexOf('document.addEventListener("mouseup"'));""",
     """  const md98 = g98.slice(g98.indexOf('document.addEventListener("mousedown"'),
    g98.indexOf('document.addEventListener("mouseup"', g98.indexOf('document.addEventListener("mousedown"')));""",
     "mousedown pin slice"),
]
for old, new, label in edits:
    n = text.count(old)
    if n != 1:
        print(f"ANCHOR FAIL [{label}]: {n} occurrence(s)")
        sys.exit(1)
    text = text.replace(old, new)
    print(f"ok [{label}]")
T.write_text(text)
print("RE-PINS COMPLETE")
