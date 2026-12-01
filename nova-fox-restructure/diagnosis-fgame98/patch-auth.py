#!/usr/bin/env python3
# F-GAME-98 addendum fix (EE 1631): the sign-in card (#authprompt).
# Applies to builds/demo140 in ~/nf-wt-fgame98. Exact anchors; any
# miss aborts before any write.
import sys
from pathlib import Path

D = Path.home() / "nf-wt-fgame98" / "builds" / "demo140"
edits = []  # (path, old, new, label)

G = D / "game3.js"
S = D / "page3.html"
T = D / "test3.mjs"

# --- A1: mousedown splash branch spares the card ---
edits.append((G, """  if (state.splash) {
    dismissSplash();
    // A2-MOVE (Play 1, item 1): a first click on the world takes the
""", """  if (state.splash) {
    // F-GAME-98 (addendum, EE 1631): a press inside the sign-in card
    // belongs to the card. The card is a splash-state surface, and
    // this branch dismissed the splash — and the card with it — on
    // ANY press, so the press meant to focus its code field
    // destroyed the card before the click could land: the card was
    // unusable by mouse. Presses elsewhere keep the splash's rule
    // (click anywhere steps it aside).
    if (e.target && e.target.closest && e.target.closest("#authprompt")) return;
    dismissSplash();
    // A2-MOVE (Play 1, item 1): a first click on the world takes the
""", "A1 mousedown guard"))

# --- A2: keydown splash dismissal spares the card ---
edits.append((G, """  if (state.splash) dismissSplash(); // any key steps the panel aside (#15)""",
"""  if (state.splash && !(e.target && e.target.closest && e.target.closest("#authprompt"))) dismissSplash(); // any key steps the panel aside (#15) — F-GAME-98 (addendum): a key aimed at the sign-in card is the card's, not the splash's (its field returns at the typing guard above; its buttons are not typing targets)""",
"A2 keydown guard"))

# --- A3: TOUCH_UI names the card ---
edits.append((G, """  "#audio-panel, #ideas, #crafting";""",
"""  "#audio-panel, #ideas, #crafting, #authprompt";""", "A3 TOUCH_UI"))

# --- A4: dismissSplash comment tells the truth ---
edits.append((G, """  // F-GROK-8: the sign-in card is a splash-state surface. On the
  // splash it sits docked at the top-left (F-GAME-5 pin: left 14,
  // top 14, width 430, clear of Begin); once the splash steps
  // aside the card steps aside with it, so it never covers the
  // objective, the hearts, or the status board's status line
  // (B) in play. Starting the game is the card's own "play free"
  // choice, taken by playing. The card was presented on load and
  // stays usable for as long as the splash is up.
""", """  // F-GROK-8: the sign-in card is a splash-state surface. Once
  // the splash steps aside the card steps aside with it, so it
  // never covers the objective, the hearts, or the status board's
  // status line (B) in play. Starting the game is the card's own
  // "play free" choice, taken by playing. The card was presented
  // on load and stays usable for as long as the splash is up.
  // F-GAME-98 (addendum, EE 1631): the card sits viewport-centered
  // (the A2-SKYSSO dock at the top-left, F-GAME-5 era, answered an
  // overlap with the splash panel's controls; the card is now the
  // splash's foreground while it is up, and its own dismiss button
  // steps it aside and uncovers Begin). "Stays usable" is kept by
  // the input handlers: a press or a key aimed at the card no
  // longer dismisses the splash out from under it.
""", "A4 dismissSplash comment"))

# --- B1: page3.html A2-SKYSSO comment ---
edits.append((S, """  /* A2-SKYSSO fixture fix (F-GAME-5): the card is docked to the
     top-left corner (inline left:14px;top:14px on #authprompt).
     The old centered placement (left:50%;top:18%;translateX(-50%))
     sat over the centered splash panel, and its SSO button / login
     code field intersected the splash panel's own begin and
     Controls buttons at 2560x1600 and 1280x800. In the corner the
     card's rect and all four of its controls clear every splash
     and load-surface control at both sizes (measured, zero
     intersections), and the worldPoint probe fractions
     (x >= 0.36 of the canvas) stay right of the card. */
""", """  /* A2-SKYSSO fixture fix (F-GAME-5) docked this card to the
     top-left corner: the earlier centered placement's controls
     intersected the splash panel's own begin and Controls
     buttons. F-GAME-98 (addendum, EE 1631) centers the card
     again — Will's standing ask for the login surface (EE 1361;
     his report: the box "still isn't centered") — under a modal
     reading: while the card is up it is the splash's foreground
     (z-index 60), so its controls meet the player, not the
     splash's; the card's own "play free — dismiss" button steps
     it aside and uncovers Begin. The card is display:none
     outside the splash, so in play it intercepts nothing, and
     the worldPoint probes are unaffected. Pointer-events: the
     card is a real surface while up (container auto) — the
     F-GAME-5-era through-click discipline (container none) let
     a press on the card's body land on the splash beneath and
     dismiss both, which is the dismissal F-GAME-98 ends. */
""", "B1 shell comment"))

# --- B2: pointer-events discipline ---
edits.append((S, """  #authprompt { pointer-events: none; }""",
"""  #authprompt { pointer-events: auto; }""", "B2 pointer-events"))

# --- B3: the card's inline placement ---
edits.append((S, """<div class="overlay hudpanel" id="authprompt" style="display:none;left:14px;top:14px;width:min(430px,92vw);z-index:60;text-align:left">""",
"""<div class="overlay hudpanel" id="authprompt" style="display:none;left:50%;top:50%;transform:translate(-50%,-50%);width:min(430px,92vw);z-index:60;text-align:left">""",
"B3 card centered"))

# --- C1: the auth: pin (test ~9265) comment + assertion ---
edits.append((T, """  // A2-SKYSSO correction: the prompt intercepts pointer events ONLY
  // on its interactive controls — its container box is transparent
  // to clicks/taps, so a world-owned point exists beside/around it
  // (Jenkins #34: the drag legs' worldPoint probe found only the
  // overlay on demo69). Structure pinned against page3.html source.
""", """  // A2-SKYSSO correction (superseded in part by F-GAME-98, EE
  // 1631): the prompt once intercepted pointer events ONLY on its
  // controls (container transparent), so a world-owned point
  // existed beside it (Jenkins #34). That through-click container
  // is what let a press on the card's body land on the splash and
  // dismiss both; the card is now a real surface while it is up
  // (display:none in play, so world probes in play keep their
  // points). Structure pinned against page3.html source.
""", "C1a auth pin comment"))
edits.append((T, """  check("auth: authprompt intercepts pointer events only on its controls (container none, controls auto)",
    /#authprompt \\{ pointer-events: none; \\}/.test(authPageSrc)
""", """  check("auth: authprompt is a real surface while up (container auto, controls auto) — F-GAME-98 addendum",
    /#authprompt \\{ pointer-events: auto; \\}/.test(authPageSrc)
""", "C1b auth pin"))

# --- C2: F-GAME-5 placement pins, re-pinned under F-GAME-98 ---
edits.append((T, """  check("F-GAME-5: auth card is docked to the top-left corner (left:14px;top:14px), clear of the centered splash panel's controls",
    authDiv.includes("left:14px") && authDiv.includes("top:14px"));
  check("F-GAME-5: the old centered placement that overlapped the splash buttons is gone (no top:18%, no left:50%, no translateX(-50%))",
    authDiv !== "" && !authDiv.includes("top:18%") && !authDiv.includes("left:50%") && !authDiv.includes("translateX(-50%)"));
""", """  check("F-GAME-5 placement, superseded by F-GAME-98 (EE 1631): auth card is viewport-centered (left:50%, top:50%, translate(-50%,-50%)) — Will's centered-login ask; the card is the splash's foreground while up and its dismiss uncovers Begin",
    authDiv.includes("left:50%") && authDiv.includes("top:50%") && authDiv.includes("translate(-50%,-50%)"));
  check("F-GAME-98: the A2-SKYSSO dock is gone (no left:14px, no top:14px on the card)",
    authDiv !== "" && !authDiv.includes("left:14px") && !authDiv.includes("top:14px"));
""", "C2 placement re-pins"))
edits.append((T, """  check("F-GAME-5: pointer-events discipline unchanged (container none, controls auto)",
    /#authprompt \\{ pointer-events: none; \\}/.test(pgFix)
""", """  check("F-GAME-5 pointer-events, superseded by F-GAME-98 (EE 1631): the card is a real surface while up (container auto, controls auto)",
    /#authprompt \\{ pointer-events: auto; \\}/.test(pgFix)
""", "C2b pointer-events re-pin"))

# --- C3: new F-GAME-98 addendum pins, appended inside the block ---
edits.append((T, """  check("F-GAME-98: the built page carries the guard (index.html is the shipped artifact)",
    built98.includes("isTypingTarget"));
}
""", """  check("F-GAME-98: the built page carries the guard (index.html is the shipped artifact)",
    built98.includes("isTypingTarget"));
  const md98 = g98.slice(g98.indexOf('document.addEventListener("mousedown"'),
    g98.indexOf('document.addEventListener("mouseup"'));
  check("F-GAME-98 (addendum): a press inside the sign-in card is the card's — the mousedown splash branch steps aside for it, before any dismissal",
    md98.includes('e.target.closest("#authprompt")') &&
    md98.indexOf('e.target.closest("#authprompt")') < md98.indexOf("dismissSplash()"));
  check("F-GAME-98 (addendum): a key aimed at the sign-in card does not dismiss the splash out from under it",
    kd98.includes('!(e.target && e.target.closest && e.target.closest("#authprompt"))'));
  check("F-GAME-98 (addendum): the touch path spares the card too (TOUCH_UI names #authprompt)",
    g98.includes('"#audio-panel, #ideas, #crafting, #authprompt"'));
  const pg98 = readFileSync(new URL("./page3.html", import.meta.url), "utf8");
  const authDiv98 = (pg98.match(/<div class="overlay hudpanel" id="authprompt" style="([^"]*)"/) || [])[1] || "";
  check("F-GAME-98 (addendum): the sign-in card renders viewport-centered (left:50%, top:50%, translate(-50%,-50%))",
    authDiv98.includes("left:50%") && authDiv98.includes("top:50%") && authDiv98.includes("translate(-50%,-50%)"));
  check("F-GAME-98 (addendum): the card is a real surface while up (container pointer-events auto)",
    /#authprompt \\{ pointer-events: auto; \\}/.test(pg98));
  check("F-GAME-98 (addendum): the built page carries the card guard and the centered card",
    built98.includes('closest("#authprompt")') && built98.includes("translate(-50%,-50%)"));
}
""", "C3 new pins"))

# verify all anchors first
by_path = {}
for path, old, new, label in edits:
    text = by_path.setdefault(path, path.read_text())
    n = text.count(old)
    if n != 1:
        print(f"ANCHOR FAIL [{label}] in {path.name}: {n} occurrence(s)")
        sys.exit(1)
    by_path[path] = text.replace(old, new)
    print(f"ok [{label}]")
for path, text in by_path.items():
    path.write_text(text)
    print(f"wrote {path}")
print("PATCH COMPLETE")
