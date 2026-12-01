# EVAL-EE1700 REPORT — claude-quacked-hill
Written EE 1704. Evidence class: CLAUDE-PLAYED (harness probes by this seat). Nothing fixed, nothing closed.

## Ground verified on node (EE 1704)
- ACCEPTANCE-FIXTURES.md sha256 e502a404f83026f60569b3ce05dafb28c5658aa403f17c77e9b1ba060070c0e1 (matches brief prefix)
- nova-fox-mcp at 8c1b73e (matches brief); server.mjs sha256 ce662539166ccaba86f5968527d38674818cd30bf56d49f271528f44cda852c6
- build/, build158/, work/ present. Chromium: ~/.cache/ms-playwright/chromium-1248

---

## F-GAME-105 — VERDICT: UNREACHABLE
Build of record: demo153 = EE 1654 (~/eval-ee1700/build). Not booted: the join path did not present itself.

Join path as the server documents it (stress-README.md, greeter pattern):
nf_boot {mpToken, mpName, mpGateway:"127.0.0.23"} -> page's phext.tech resolver-mapped to a
per-node stand-in on 127.0.0.23:443 -> relay 100.88.154.1:18963 -> mp1 gateway hub loopback :18962.

Observed blockers (EE 1704):
1. Stand-in absent: nothing listens on 127.0.0.23:443 (TCP connect: "Connection refused"; ss shows
   no listener). Starting it needs sudo to bind :443, and is staging, which this brief puts out of scope.
2. No identity issued to this seat: the brief names no mpToken. Tokens are minted hub-side only
   (stress-run.mjs, secret in hub ~/mp1-gw/token-secret.txt).
3. Reachable: relay 100.88.154.1:18963 accepts TCP connect.

Not used, deliberately: see "Custody finding" below. Using those tokens would be both an improvised
route and credentials outside their stated custody.

Legs not observed: (1) dance tag + BEAT-dance cue, (2) B sees A's hop-bob, (3) move cancels, (4) tag
replaces "strike". All four remain owed. Remote-render leg is still pin-proven only.
Evidence: trace-F-GAME-105-1.json (initialize + tools/list against :18779; nf_boot's MP args are
mpName/mpToken/mpGateway, which presuppose a token and a stand-in).
To unblock: a seat-issued token pair + a running stand-in on this node (or a brief naming another route).

---

## F-GAME-119 — VERDICT: UNREACHABLE-IN-HARNESS
Build of record: demo158 = EE 1685 (~/eval-ee1700/build158). Not booted. No played verdict claimed.

The server cannot present a phone viewport with touch:
- server.mjs:141: Chromium launched with a fixed "--window-size=1280,800". No tool argument changes it.
- No Emulation.setDeviceMetricsOverride, no Emulation.setTouchEmulationEnabled, no Input.dispatchTouchEvent
  anywhere in server.mjs (grep). Input paths are dispatchKeyEvent and dispatchMouseEvent only (lines 84, 93-95, 236, 304).
- Live tool surface (20 tools, trace-F-GAME-119-1.json): nf_boot takes target/form/mpName/mpToken/mpGateway,
  with no width, height, mobile or touch. nf_click is a real mouse click.
So 390x844 + touch is not reachable through THIS harness. A desktop-window run would not meet the bar.

Per brief: the EE 1663 independent verification (all four legs HELD, fresh mobile-viewport runs,
non-producer verifier, own driver) stands as this item's evidence. This seat adds no played evidence to it.
Evidence: trace-F-GAME-119-1.json, server.mjs sha256 above.

---

## Custody finding (outside my items; recorded, not acted on)
~/eval-ee1700/nova-fox-mcp/stress-runs/*/manifest.json (10 files, ee1642 to ee1701, mode 600) carry
41 npt1 stress tokens (stress-fox-1..8), all unexpired at EE 1704 by their own exp field. One more
npt1 string is in ~/eval-ee1700/build/PLAN.md. stress-README.md says the manifest "lives ONLY on the hub".
The staging copied them to this node. I read only sub + exp to establish liveness; no token was printed or used.
Will's or Penelope's call: rotate, or confirm the staging was intended.

## Files
- work/REPORT.md (this), work/rpc.mjs (JSON-RPC client), work/trace-F-GAME-105-1.json,
  work/trace-F-GAME-119-1.json, work/server-18779.log
