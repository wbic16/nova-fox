#!/usr/bin/env python3
import pathlib
p = pathlib.Path.home() / "nf-env/areas/demo35/engine/integration/page3.html"
t = p.read_text(encoding="utf-8")

def sub(old, new, n=1):
    global t
    assert t.count(old) == n, f"count {t.count(old)} != {n} for: {old[:80]!r}"
    t = t.replace(old, new)

# --- D1) the skills line's home + dress --------------------------------------
sub(
"""  #purse.pulse { animation: pursepulse .7s ease; }""",
"""  #purse.pulse { animation: pursepulse .7s ease; }
  /* EE 1037 (item 4): the fight skills' line, under the purse —
     parchment gold on the dark, the plaques' register. */
  #skills { margin-top: 3px; max-width: 320px; font-size: 12px; color: #cbb27f; }""")

sub(
"""  <div id="purse" title="your purse — click for the board and the ladder shop"></div>""",
"""  <div id="purse" title="your purse — click for the board and the ladder shop"></div>
  <div id="skills"></div>""")

# --- D2) the plaques take the corpus's engraved register ----------------------
# EE 1037 (item 2): the intro card's rule was nova cyan; the corpus's
# text artifacts are engraved serif caps in parchment gold. The rule
# takes the declaration's mid gold, the name warms toward candle-
# white; the epithet keeps the teal — the second light.
sub(
"""  #introcard .rule { height: 2px; background: linear-gradient(90deg, transparent, #00d9ff, transparent); margin: 10px 0; }""",
"""  #introcard .rule { height: 2px; background: linear-gradient(90deg, transparent, #cc964d, transparent); margin: 10px 0; }""")

sub(
"""  #intro-name {
    font-family: Georgia, serif; font-size: 40px; letter-spacing: 0.18em; color: #fff;
    text-shadow: 0 3px 14px #000;
  }""",
"""  #intro-name {
    font-family: Georgia, serif; font-size: 40px; letter-spacing: 0.18em; color: #fdf6dd;
    text-shadow: 0 3px 14px #000;
  }""")

# The powerup card was already golden; its golds align to the
# declaration's exact pair (#f9dd74 light over #cc964d braid).
sub(
"""  #powercard .kick {
    font-size: 12px; letter-spacing: 0.34em; color: #ffd76a;
    text-transform: uppercase; text-shadow: 0 1px 6px #000;
  }""",
"""  #powercard .kick {
    font-size: 12px; letter-spacing: 0.34em; color: #f9dd74;
    text-transform: uppercase; text-shadow: 0 1px 6px #000;
  }""")

sub(
"""  #powercard .rule {
    height: 2px; width: min(430px, 74vw); margin: 10px auto;
    background: linear-gradient(90deg, transparent, #ffd76a, transparent);
  }""",
"""  #powercard .rule {
    height: 2px; width: min(430px, 74vw); margin: 10px auto;
    background: linear-gradient(90deg, transparent, #cc964d, transparent);
  }""")

sub(
"""  #power-name {
    font-family: Georgia, serif; font-size: clamp(26px, 5.2vw, 46px);
    letter-spacing: 0.12em; color: #ffe9a8; text-transform: uppercase;""",
"""  #power-name {
    font-family: Georgia, serif; font-size: clamp(26px, 5.2vw, 46px);
    letter-spacing: 0.12em; color: #f9dd74; text-transform: uppercase;""")

p.write_text(t, encoding="utf-8")
print("page3 edits applied (skills line, plaques)")
