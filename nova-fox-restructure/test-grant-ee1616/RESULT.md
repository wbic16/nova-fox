# Test grant for Will — mint run (EE 1617, gateway-stamped)

Purpose: let Will walk purchase-by-email → claim → account → home-coordinate
end to end without publishing the Gumroad product. Privacy: Will's email and
the key appear nowhere in this file; the key lives only in the gateway's
0600 operational record on awsbox (giveaway-claims.json), by design, so a
lost email can be re-sent by hand.

## What was done (the genuine lane, no shortcuts)

1. Claim submitted through the live gateway's own POST /api/v2/giveaway,
   claimant = Will (his approval address from server config), name
   "Will Bickford". Recorded PENDING, claim id gw-d19a8263, claimed EE 1617.
   Channel state before: open, 0 of 100 granted, 0 pending.
2. Approval executed by opening the gateway's own signed Approve link
   (token produced by the gateway's own giveaway_token function) against
   the live service — the same giveaway_decide path a click in the
   approval email takes: cap re-checked under the lock, NFG key minted,
   `gift-issued|<hash>|giveaway` appended to the economy ledger, claim
   marked approved at EE 1617.

## Verification (evidence)

- Claims record: 1 claim, status approved, decided EE 1617, key present
  (NFG shape), key hash present.
- Uptake (GET /api/v2/giveaway/uptake): claims 1, approved 1, keys_issued 1,
  redeemed 0, first_sessions 0, remaining 99, channel open.
- Ledger read-back (SQ select on the economy scroll): the gift-issued line
  for this grant's hash IS present; NO gift-redeemed line for it — the
  grant stands unclaimed in-game, so Will's first entry is genuinely his.
  (Verification was read-only; the key was never presented to the license
  door, so no first-session stamp was burned by the check.)

## THE BLOCKER — email delivery is down (the walk's first real finding)

Both channel emails FAILED delivery and were spooled on awsbox
(~/nova-phox/giveaway-mail/, 2 .eml files):

- "Nova Fox giveaway: new claim to approve (0 of 100 given)" — spooled
  2026-11-30 02:33:24 CST after MX failure.
- "Your Nova Fox key" — spooled 2026-11-30 02:33:27 CST after MX failure.

Service log, both times: Gmail MX answered SMTP 550 5.7.26 — "Your email
has been blocked because the sender is unauthenticated. Gmail requires
all senders to authenticate with either SPF or DKIM." Gateway mail mode
is direct MX from giveaway@phext.tech; NP_DKIM_ENABLED is still 0 and the
phext.tech SPF/DKIM TXT records are not live. This is not a giveaway-only
problem: with the approval address on Gmail, NO real claimant's approval
request or key would arrive either — the channel's whole email leg is
dark until authentication is published.

Unblock (Will's DNS step, records already prepared in
~/workspace/nova-fox/SPF-DKIM-RECORDS.md): publish the SPF TXT (@) and the
DKIM TXT (nf1._domainkey) for phext.tech → flip NP_DKIM_ENABLED 0→1 in
~/nova-phox/gateway.env on awsbox → restart nova-phox-api.service →
re-send Will's key mail from the claims record → verify delivery +
Authentication-Results. Then the walk below starts from his inbox as
designed.

## The walk, in player terms (once mail flows)

1. Inbox: "Nova Fox giveaway: new claim to approve (0 of 100 given)" from
   Nova Fox <giveaway@phext.tech> — for this test claim it is already
   settled; opening Approve now honestly reports "already approved".
   (For any real claimant, this email is Will's one-click control point.)
2. Inbox: "Your Nova Fox key" — body: "Will said yes — here is your copy
   of Nova Fox." + the key on its own line + "Start Nova Fox and enter
   this key where the game asks for your license key."
3. In the game (fox.phext.io, EE 1603 build as installed): the sign-in
   surface offers "Sign in with phext.tech, or enter a login code — a
   Gumroad license key, or a gift key (NFG-…)". Paste the key as the
   login code. The full game opens; redemption writes his purchase claim
   and his identity is issued from his name.
4. Board (B key): the identity section shows his written ID + Home line
   and the home-coordinate chooser (paid + issued). He picks his own
   coordinate or keeps the holographic default; reset restores default.

## Now vs after the next ship

- NOW: the grant exists and is walkable from step 3 the moment he has the
  key — but the key can only reach him by email, and email is blocked
  (above). On the current EE 1603 build the board shows the identity
  section only once paid+issued; a free/unissued board shows nothing
  (the F-GAME-45 finding).
- AFTER the next consumer ship (carrying ee1611-fgame45-account): the
  board always renders "Your account" — granted: name, full ID,
  "Your number: $N · Arrived: EE ⟨ee⟩", Home (chosen/default);
  paid-but-unissued and free states worded honestly. The home chooser
  itself is unchanged and already live for paid+issued players.

## Other path findings, named plainly

- Discoverability: nothing in the game or on the claim page tells a
  player the giveaway page exists (the design left the link as a
  follow-up "whenever Will wants it") — a player who wasn't handed the
  https://phext.tech/api/v2/giveaway URL cannot find the channel.
- The key email's instruction ("enter this key where the game asks for
  your license key") does not name the actual surface (the login-code
  field beside phext.tech sign-in). A first-time player has to hunt.
- Approval-before-key ordering is invisible to the claimant: after
  claiming, a claimant hears nothing until Will decides — by design,
  but combined with the mail failure a claim currently vanishes into
  silence from the claimant's side.
