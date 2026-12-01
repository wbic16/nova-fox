# REPORT — claude-moon-beam — EVAL-EE1700 — EE 1703 (2026-11-30T12:39:41Z)

Evaluator seat. Build of record: demo153 = EE 1654 (~/eval-ee1700/build). Evidence class: CLAUDE-PLAYED was intended; nothing was played.

## Blocker (applies to all three items)
No Chromium exists on this node. Observed at EE 1703:
- NF_CHROME: unset.
- The server's default browser path does not exist: ls /home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome -> No such file or directory.
- ~/.cache/ms-playwright: absent. ~/.cache holds: claude, claude-cli-nodejs, JNA, motd.legal-displayed, node-gyp, openclaw, pip, sccache.
- which chromium chromium-browser google-chrome: nothing. snap: none. dpkg: no chromium package.
- Whole-disk search (-xdev) for chrome / chromium* / headless_shell / chrome-headless-shell / google-chrome* / ms-playwright*: only kernel driver dirs, apparmor profiles, a bash completion, and the playwright-core JS library under ~/.npm-global/lib/node_modules/openclaw/. That is library code. No file over 5 MB there, and no browser binary over 50 MB anywhere on the node.
Per brief ("If no Chromium exists on your node at all, every played item below is UNREACHABLE ... report it and stop; do not improvise another route"): stopped. The MCP server was not spawned. No client script, no traces, no screenshots.
Staged inputs verified present: ACCEPTANCE-FIXTURES.md sha256 e502a404f83026f60569b3ce05dafb28c5658aa403f17c77e9b1ba060070c0e1 (matches brief); nova-fox-mcp/ (server.mjs present); build/ (game3.js, index.html present); work/ was empty.

## F-GAME-51 — VERDICT — UNREACHABLE
Build EE 1654 (demo153). Bar: monster velocity changes only through bounded acceleration; no monster exceeds the normal ceiling 1.939275; report the max observed speed.
Observed: no session, so no velocity samples. Max observed speed: none measured.
Evidence: none beyond the blocker above. Not folded into any F-83 trace, because no F-83 trace exists.

## F-GAME-83 — VERDICT — UNREACHABLE
Build EE 1654 (demo153). Bar: swing renders at 0.5x its EE 1532 size for bare paw, sword, Star Lance; damage, range, timing, hit detection unchanged.
Observed: no session. No swing screenshots, no arc measurement. Which weapons are obtainable in-session is unknown: unprobed.
Evidence: none beyond the blocker.

## F-GAME-85 — VERDICT — UNREACHABLE
Build EE 1654 (demo153). Bar: "wash your hands!" fires in Delta Wood's river channel, not on a dry control stretch.
Observed: no session, so neither the dry control nor the channel walk happened. Both the firing leg and the no-fire leg are unobserved.
Evidence: none beyond the blocker.

## Ground in the brief
No fixture ground proved wrong on this node. The brief's browser contingency applied as written.

## What would unblock
A Chromium binary on moon-beam (a Playwright chromium install, or NF_CHROME pointed at one). The brief says fetch nothing, so I fetched nothing.
