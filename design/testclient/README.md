# Nova Fox test client — REST + MCP surface for the real game

A programmatic surface for a running Nova Fox. Builders (agents) connect
to a live game session and observe/drive it through an API instead of
browser automation; the same surface is the bring-your-own-AI door for
players. Full design, measured check results, and the auth discussion
live in `~/workspace/nova-fox/TESTCLIENT-REPORT.md`.

Node stdlib only — no dependencies.

## Pieces

- `server.mjs` — the API server. Serves a build tree's game page with
  `bridge.js` injected at serve time (the tree on disk is never
  modified), and exposes the REST + MCP surfaces.
- `bridge.js` — rides inside the game page. Samples the live game
  (state, subspace, economy, narration) and executes commands through
  the game's real input path: synthetic keyboard events the game's own
  handlers process (notes, walking, turning, G for gravity, N for Fox
  Vision). It never writes game state. Two documented exceptions:
  strike calls the game's `tryStrike()` entry (the F key's meaning is
  scheme-dependent; both real input paths converge there), and
  dismiss-splash calls the game's own `dismissSplash()`.
- `client.mjs` — `NfClient` library + CLI.
- `launch.mjs` — starts the server plus a headless Chrome holding the
  game (a temp copy of the page with the bridge inlined, loaded via
  file:// — see the report for why), and waits for a live session.
  No remote-debugging port is opened: the shared-CDP-port collision
  class that broke the old e2e harness cannot occur.
- `checks.mjs` — the check suite: the portal regression legs from
  PORTAL-DIAGNOSIS.md (off-center approach, uphill opening, an 18.3°
  veer as data) plus smoke (spawn state, tune crossing home, gravity
  flip, once-per-day refusal, Fox Vision capability). Reports
  PASS / FAIL / ABSENT (the build doesn't carry the feature).

## Run it

```sh
# server alone (then open /game/ in a browser, or point a client at it)
node server.mjs --tree ../integration --port 8979

# the check suite against a build tree
node checks.mjs --tree ../demo7 --out results-demo7.json

# CLI against a running server
NF_URL=http://127.0.0.1:8979 node client.mjs state
NF_URL=http://127.0.0.1:8979 node client.mjs tune 1 4 9
NF_URL=http://127.0.0.1:8979 node client.mjs walk 4000
```

## Auth, briefly

Observing is open (state / marks / events / track / sessions need no
token). Acting requires the actor token —
`Authorization: Bearer <token>` — generated on first run into
`./.token` (mode 0600), or supplied via `--token` / `$NF_TOKEN`.
`--readonly` refuses every action. MCP tools follow the same rule.
The open policy questions this raises for the player-facing surface
are Will's to rule; they are listed in the report, not decided here.
