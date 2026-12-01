#!/usr/bin/env python3
# demo34 (EE 1034 batch) page3.html: the purse element + coin
# floaters (item 4), the field-guide container (item 2), and the
# flight key in the help line (item 5).
import sys

def rep(src, old, new, n=1):
    c = src.count(old)
    assert c == n, f"anchor count {c} != {n} for: {old[:70]!r}"
    return src.replace(old, new)

for d in sys.argv[1:]:
    p = d + "/page3.html"
    s = open(p).read()

    # CSS for the purse + floaters, beside the invline rule
    s = rep(s,
      '  #invline { font-size: 12px; color: #5fe8d8; margin-top: 2px; max-width: 260px; }',
      '  #invline { font-size: 12px; color: #5fe8d8; margin-top: 2px; max-width: 260px; }\n'
      '  /* EE 1034 (item 4): the purse — coins on their own line, always visible. */\n'
      '  #purse { margin-top: 6px; max-width: 260px; cursor: pointer; font-size: 13px; color: #ffd97a; }\n'
      '  #purse .pursechip { display: block; font-size: 11px; color: #9fe8ff; margin-top: 1px; }\n'
      '  #purse .pursetrack { display: block; height: 3px; background: rgba(255,217,122,.18); border-radius: 2px; margin-top: 4px; overflow: hidden; }\n'
      '  #purse .pursefill { display: block; height: 100%; background: #ffd97a; border-radius: 2px; transition: width .6s ease; }\n'
      '  #purse .pursehnt { display: block; font-size: 10px; color: #5f7194; margin-top: 2px; }\n'
      '  #purse.pulse { animation: pursepulse .7s ease; }\n'
      '  @keyframes pursepulse { 0% { transform: scale(1); } 30% { transform: scale(1.06); } 100% { transform: scale(1); } }\n'
      '  #coinfloat { position: relative; max-width: 260px; }\n'
      '  .coinfloat { position: absolute; right: 0; top: 0; font-size: 13px; color: #ffd97a; pointer-events: none; animation: coinrise 2s ease-out forwards; }\n'
      '  @keyframes coinrise { 0% { opacity: 0; transform: translateY(6px); } 15% { opacity: 1; } 100% { opacity: 0; transform: translateY(-26px); } }')

    # the elements, under the inventory line in the top-right panel
    s = rep(s,
      '  <div id="invline"></div>',
      '  <div id="invline"></div>\n'
      '  <div id="purse" title="your purse — click for the board and the ladder shop"></div>\n'
      '  <div id="coinfloat"></div>')

    # the field guide section, above the ladder shop
    s = rep(s,
      '  <div id="board-shop"></div>',
      '  <h3>The field guide — what things are for</h3>\n'
      '  <div class="sub">Every thing you can hold, what it does, and how you use it — the weapons and charms out in the world, and the ladder\'s rungs below.</div>\n'
      '  <div id="board-guide"></div>\n'
      '  <div id="board-shop"></div>')

    # the help line learns the flight key
    s = rep(s,
      '<b>G</b> flip down ·',
      '<b>G</b> flip down · <b>H</b> fly (the bought, and dragon-slayers) ·')

    open(p, "w").write(s)
    print("page3.html patched OK in", d)
