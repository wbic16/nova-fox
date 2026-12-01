# Gmail spam placement — phext.tech gateway mail (EE 1620)

> **EE 1651 supersession:** the rDNS/EIP route in "Will's remaining
> steps" below was **DROPPED by Will's word** ("drop any EIP bs for
> now - deal with it") — steps 1–4 there are **not asks** and are not
> to be re-surfaced. The problem is handled gateway-side; see
> `../mail-mitigation-ee1651/RESULT.md`.

Will's report: both gateway messages (signed key re-send + a giveaway
approval mail) were ACCEPTED by Gmail (250) but placed in Spam.
Delivery proven; placement is the defect. Both messages were
DKIM-signed and SPF/DKIM-aligned — authentication was never the
failure.

## Ranked causes (evidence per cause)

1. **Generic EC2 PTR on the sending IP.** Ranch-node dig (via
   1.1.1.1): `44.248.235.76 → ec2-44-248-235-76.us-west-2.compute.
   amazonaws.com`, which forward-resolves back to the IP (FCrDNS
   holds) but has no relation to phext.tech. The IP introduces
   itself as an anonymous Amazon box. Owner: Will (AWS rDNS).
2. **EHLO was the box's Tailscale name.** `_mail_via_mx` called
   `smtplib.SMTP(host, 25)` with no `local_hostname`, so EHLO
   presented `socket.getfqdn()` = `awsbox.pizzly-halfmoon.ts.net`
   (hostname `ip-172-30-1-197`) — publicly unresolvable, unrelated
   to phext.tech, inconsistent with the PTR. Owner: us — FIXED.
3. **Cold sender reputation.** These were phext.tech's first-ever
   messages to Gmail: new domain, new sending identity, DMARC
   p=none. No code fix; heals with consistent authenticated volume
   + a one-time "Not spam" from Will. SPF's `~all` tail is not
   causal (the ip4 mechanism matches → pass).
4. **Plaintext SMTP hop.** The MX path never attempted STARTTLS.
   Owner: us — FIXED (opportunistic, plaintext retry on failure).
5. **Approval-mail content shape.** Two long tokenized signed URLs
   and nothing else link-like — a phishing-heuristic resemblance
   from a zero-reputation sender. Structural (the links ARE the
   control point); the near-identical, clean key mail also went to
   Spam, which ranks content below identity. Not redesigned.
6. **No MX on phext.tech** (dig: empty) and nothing listens on
   awsbox :25 inbound — a sending-only domain. Informational only;
   do NOT add an MX without an MTA behind it.

## Message audit (spooled originals, token-redacted)

- Headers present in the actual bytes: From `Nova Fox
  <giveaway@phext.tech>`, To, Subject, Date, **Message-ID
  `<…@phext.tech>`** (the EE 1413 addition verified in bytes),
  MIME-Version 1.0, Content-Type text/plain. No Reply-To (not a
  defect), no List-Unsubscribe (bulk-sender rule; this is
  one-to-one transactional mail). Text-only — not a defect.
- Alignment double-check (code + DNS): envelope sender
  `giveaway@phext.tech`; SPF authorizes 44.248.235.76 → pass,
  aligned with the From domain. DKIM `d=phext.tech` = From domain
  → aligned. DMARC passes on either leg. NOT the defect.

## Fixes landed (EE 1620)

- `NP_MAIL_EHLO` config (default `phext.tech`) passed as
  `local_hostname` in both `_mail_via_mx` and `_mail_via_smtp`;
  `NP_MAIL_EHLO=phext.tech` set explicitly in gateway.env.
- Opportunistic STARTTLS in `_mail_via_mx` (fresh-connection
  plaintext retry if TLS fails).
- Backend suites 47/47 (giveaway 8, gateway 14, collect 12,
  xfactor 13); monkeypatched-transport smoke test: EHLO=phext.tech
  captured, STARTTLS taken, sendmail reached — no real mail sent.
- Deploy: backup `gateway.py.bak-ee1620-ehlo`; sha256 a054bc1b… →
  **d0064e71…** (mirror == box); service restarted, active, public
  state endpoint healthy. No test mail sent to Will.

## Will's remaining steps (prepared)

1. NFSN DNS: add **A record — Name: `mail`, value `44.248.235.76`**
   (creates mail.phext.tech → the awsbox IP).
2. AWS: EC2 console → **Elastic IPs** → select `44.248.235.76` →
   **Actions → Update reverse DNS** → enter **`mail.phext.tech`**
   → Update. (If the console offers no such action on this IP, the
   fallback is the AWS reverse-DNS request via the Support Center.)
3. Tell Penny — she flips `NP_MAIL_EHLO` to `mail.phext.tech`,
   restarts the gateway, and verifies PTR/EHLO/SPF/DKIM alignment
   from a ranch node.
4. In Gmail, mark the two messages **Not spam** once — it trains
   his filter and is a positive reputation signal for the sender.

No mail-tester run: obtaining a test address needs a live web
session, and every cause above is evidenced directly from DNS,
code, and the spooled bytes.
