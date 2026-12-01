#!/usr/bin/env python3
"""demo30 progress-element fix, applied to a tree dir given as argv[1]."""
import sys
from pathlib import Path

T = Path(sys.argv[1])

def sub(path, old, new, count=1):
    p = T / path
    s = p.read_text(encoding="utf-8")
    assert s.count(old) == count, f"{path}: anchor {s.count(old)} != {count}: {old[:50]!r}"
    p.write_text(s.replace(old, new), encoding="utf-8")
    print("edited", path)

# page3.html: progress element out of the splash, fixed overlay
sub("page3.html",
    "  #nf-progress { width: min(420px, 80vw); margin: 10px auto 0; }",
    "  #nf-progress { position: fixed; left: 50%; bottom: 26px; transform: translateX(-50%); width: min(420px, 80vw); z-index: 7; pointer-events: none; text-align: center; }")
sub("page3.html",
    """    <div id="trail-line"></div>
    <div id="nf-progress" hidden><div id="nf-progress-track"><div id="nf-progress-bar"></div></div><div id="nf-progress-note"></div></div>
""",
    """    <div id="trail-line"></div>
""")
sub("page3.html",
    '<div id="stage"></div>',
    """<div id="nf-progress" hidden><div id="nf-progress-track"><div id="nf-progress-bar"></div></div><div id="nf-progress-note"></div></div>
<div id="stage"></div>""")

# game3.js: completion is a truthful state (100%, then retire)
sub("game3.js",
    """  progress(done, total) {
    const wrap = document.getElementById("nf-progress");
    if (!wrap) return;
    if (total <= 0 || done >= total) { wrap.hidden = true; return; }
    wrap.hidden = false;
    const bar = document.getElementById("nf-progress-bar");
    if (bar) bar.style.width = Math.round((done / total) * 100) + "%";
    const note = document.getElementById("nf-progress-note");
    if (note) note.textContent = "Joy's voice is arriving… " + Math.round((done / total) * 100) + "%";
  },
""",
    """  progress(done, total) {
    const wrap = document.getElementById("nf-progress");
    if (!wrap) return;
    if (total <= 0) { wrap.hidden = true; return; }
    const bar = document.getElementById("nf-progress-bar");
    const note = document.getElementById("nf-progress-note");
    if (done >= total) {
      // Complete is a state, not a disappearance: show the full bar
      // briefly, then retire. Every increment was a real byte.
      wrap.hidden = false;
      if (bar) bar.style.width = "100%";
      if (note) note.textContent = "Joy's voice has arrived";
      setTimeout(() => { wrap.hidden = true; }, 900);
      return;
    }
    wrap.hidden = false;
    if (bar) bar.style.width = Math.round((done / total) * 100) + "%";
    if (note) note.textContent = "Joy's voice is arriving… " + Math.round((done / total) * 100) + "%";
  },
""")
print("fix applied")
