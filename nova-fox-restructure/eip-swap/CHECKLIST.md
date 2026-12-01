# ⛔ DROPPED (EE 1651) — Elastic IP swap — blast-radius inventory + checklist (EE 1621)

> **DROPPED by Will's word, EE 1651 (2026-11-30, cited EE ~1652): "drop any
> EIP bs for now - deal with it."** The swap is **not an open task, not a
> blocker, and not to be re-surfaced** as a next step or an ask in any
> briefing. The spam-placement problem it was meant to solve is handled
> gateway-side instead (see `../spam-diagnosis-ee1620/` and the EE 1651
> mitigation record). This inventory stays on file, unchanged below,
> purely as the record of what the swap *would* have touched — it is
> live again only if Will revives it by name.

**Situation:** awsbox's public address `44.248.235.76` is an auto-assigned EC2
public IP, **not** an Elastic IP (Will, EE ~1655: it is not in his Elastic IPs
list). Consequences: AWS will not set reverse DNS on it, and it can change on
any stop/start. The mail fix (PTR → mail.phext.tech) therefore requires an
Elastic IP — which means the box's public address **will change**:

- OLD: `44.248.235.76`
- NEW (EIP, Will allocates): `________________`

**This file is inventory + checklist only. Nothing was changed in this leg.**
All live DNS below was verified from aletheia-core (ranch node, real resolver)
at EE 1621 — never from this VM.

⚠️ **Do not stop/start the instance before the swap.** On the current
auto-assigned address, a stop/start hands the box a random new address with
none of the records below updated — an uncontrolled version of this swap.

---

## 1. Live DNS pointing at the OLD address (verified EE 1621)

### A records — phext.tech zone (NFSN)
| Record | Now | Change to |
|---|---|---|
| `phext.tech` (apex) A | 44.248.235.76 | NEW |
| `www.phext.tech` A | 44.248.235.76 | NEW |
| `mail.phext.tech` A | 44.248.235.76 | NEW |

### TXT records — phext.tech zone (NFSN)
| Record | Now | Change to |
|---|---|---|
| `phext.tech` TXT (SPF) | `v=spf1 ip4:44.248.235.76 ~all` | `v=spf1 ip4:NEW ~all` |
| `nf1._domainkey.phext.tech` TXT (DKIM) | key only, no IP | **no change** |
| `_dmarc.phext.tech` TXT | `v=DMARC1; p=none` | **no change** |

### A records — phext.io zone
| Record | Now | Change to |
|---|---|---|
| `phext.io` A | 44.248.235.76 | NEW |
| `fox.phext.io` A | 44.248.235.76 | NEW |
| `edit.phext.io` A | 44.248.235.76 | NEW |
| `docs.phext.io` A | 44.248.235.76 | NEW |
| `mutable.phext.io` A | 44.248.235.76 | NEW |
| `mootable.phext.io` A | 44.248.235.76 | NEW |
| `console.phext.io` A | 44.248.235.76 | NEW |
| `enki.phext.io` A | 44.248.235.76 | NEW |
| `register.phext.io` A | 44.248.235.76 | NEW |

phext.io's own SPF TXT is include-based (`include:dc-…._spfm.phext.io` →
Google) — no IP literal, **no change** (checked EE 1621).

### A records — other zones
| Record | Now | Change to |
|---|---|---|
| `mirrorborn.us` A | 44.248.235.76 | NEW |
| `wishnode.net` A | 44.248.235.76 | NEW |
| `cw.wishnode.net` A | 44.248.235.76 | NEW |
| `phextura.com` A | 44.248.235.76 | NEW |
| `www.phextura.com` | CNAME → phextura.com | follows automatically, **no change** |
| `admin.bickfordllamaranch.com` A | 44.248.235.76 | NEW |
| `bickfordllamaranch.com` (root) A | 18.236.211.222 — a **different, older box** | **do not touch** |

Checked and **not present** in DNS (nothing to swap): `api.phext.tech`,
`app.phext.tech`, `sing.phext.tech`, `wiki.phext.io`, `play.phext.io`.

Current PTR on the OLD address (for the record):
`ec2-44-248-235-76.us-west-2.compute.amazonaws.com` — the generic name at the
heart of the spam-placement problem.

## 2. Non-DNS live references (code/config that names the OLD address)

| Where | What | Hand |
|---|---|---|
| awsbox `~/fox-phext-launch/install.sh` line 25 | `PUBIP=44.248.235.76` — **hard gate**: install.sh exits FATAL unless `fox.phext.io` resolves to PUBIP. After the DNS flip, installs break until this matches NEW. | Penny (on-box + source) |
| `~/workspace/nova-fox/backend/fox-launch/install.sh` line 22 | workspace source of the same `PUBIP=` | Penny |
| `~/workspace/bickford-llama-ranch/deploy/deploy.sh` line 19 | `RANCH_HOST` default `wbic16@44.248.235.76` | Penny |
| `~/workspace/bickford-llama-ranch/deploy/ranch-ssh.sh` line 20 | `RANCH_TARGET` default `wbic16@44.248.235.76` | Penny |
| `~/workspace/bickford-llama-ranch/deploy/deploy-all.sh` lines 562–574 | hardcoded check `DOCS_IP == 44.248.235.76` for docs.phext.io | Penny |
| `~/workspace/nova-fox/SPF-DKIM-RECORDS.md` | documents the SPF record + egress address | Penny (doc update) |

Checked and **clean** (no IP literal, EE 1621): awsbox `~/nova-phox/`
(including `gateway.env` — mail config keys on names, not the address),
`/etc/nginx/` on awsbox (server names only), the workspace `gateway.py`
mirror, `~/nova-fox-wiki/` and wikibox configs on awsbox.

Historical mentions (demo PLAN.md copies, consumer evidence outputs, `.bak`
files, dated notes) are archival — they describe the address at their EE and
are **not** updated.

## 3. What does NOT depend on the public address

- **Tailnet access**: awsbox is `100.78.221.38` on the tailnet (confirmed
  on-box, EE 1621). The hub→awsbox SSH route nests over the tailnet — the
  swap cannot strand our own access. Work through the address change over
  SSH-over-tailnet as usual.
- **DKIM signing**: key + selector live on the box; signing is
  address-independent. Only the SPF `ip4:` authorisation names the address.
- **TLS certificates**: Let's Encrypt certs are name-based and stay valid.
  (HTTP-01 *renewals* need DNS pointing at the box — true again once §4
  step 5 lands.)
- **Security groups** attach to the instance, not the address — they carry
  over the EIP association unchanged. (Verify in §5 anyway.)

---

## 4. The swap, in order

### Will — AWS console
1. EC2 → **Elastic IPs → Allocate Elastic IP address**. Write the new
   address at the top of this file (NEW).
2. Select the EIP → **Actions → Update reverse DNS** → `mail.phext.tech`.
   (If the console offers no rDNS action: AWS Support Center reverse-DNS
   request for the EIP, same target value.)
3. Tell Penny the NEW address. **Do not associate yet** — step 6 is the
   point of no return and the steps around it are timed.

### Penny — pre-stage (before association)
4. Confirm from a ranch node that PTR for NEW already answers
   `mail.phext.tech`. If it doesn't, hold step 6 until it does.

### Will — the move
5. EC2 → Elastic IPs → select NEW → **Associate Elastic IP address** →
   the awsbox instance. The old auto-assigned address releases itself;
   from this moment the box answers only at NEW on the public side
   (tailnet unaffected throughout).

### Will — DNS (immediately after association)
6. phext.tech zone (NFSN): apex A → NEW · `www` A → NEW · `mail` A → NEW ·
   SPF TXT → `v=spf1 ip4:NEW ~all`.
7. phext.io zone: the nine A records in §1 → NEW.
8. Other zones: `mirrorborn.us`, `wishnode.net`, `cw.wishnode.net`,
   `phextura.com`, `admin.bickfordllamaranch.com` A → NEW.
   (During propagation — TTLs 600–3600 — some visitors still resolve the
   old address and can't reach the box. That window is inherent; it is
   why steps 6–8 follow step 5 immediately.)

### Penny — config flips (after DNS is published)
9. awsbox `~/fox-phext-launch/install.sh`: `PUBIP=` → NEW; same edit in
   the workspace source `~/workspace/nova-fox/backend/fox-launch/install.sh`.
10. `gateway.env`: `NP_MAIL_EHLO` → `mail.phext.tech`;
    `systemctl --user restart nova-phox-api.service`; confirm healthy.
11. Workspace deploy scripts: `deploy.sh` RANCH_HOST default,
    `ranch-ssh.sh` RANCH_TARGET default, `deploy-all.sh` DOCS_IP check →
    NEW. Update `SPF-DKIM-RECORDS.md` (SPF line + egress note).

## 5. Verification (Penny, from a ranch node, after propagation)

- [ ] `dig +short A` for **every** hostname in §1 → NEW, no stragglers
- [ ] `dig +short TXT phext.tech` → SPF carries `ip4:NEW`
- [ ] `dig +short -x NEW` → `mail.phext.tech`; `dig +short A mail.phext.tech`
      → NEW (forward-confirmed PTR)
- [ ] HTTPS 200 from the hub for: fox.phext.io (game + wiki),
      phext.tech (gateway state endpoint healthy), docs.phext.io,
      mirrorborn.us, cw.wishnode.net, admin.bickfordllamaranch.com,
      register.phext.io
- [ ] Mail: one gateway message to Will's Gmail → "Show original" shows
      `spf=pass` (mailfrom phext.tech) and `dkim=pass` (d=phext.tech),
      and lands in Inbox, not Spam
- [ ] install.sh DNS gate dry check on awsbox: `getent hosts fox.phext.io`
      → NEW (matches PUBIP; no install run needed)
- [ ] Tailnet route re-confirmed: hub→awsbox SSH over 100.78.221.38 still
      clean (it never depended on the public address — prove it anyway)
- [ ] Security-group spot check in the console (Will): public ingress on
      80/443 as before; nothing was keyed to the old address itself

## 6. Loose end named, not hidden

`bickfordllamaranch.com` root still points at the older box
(18.236.211.222) — the DNS-FLIP.md plan from the ranch-admin work was never
executed. It is **not** part of this swap; it is recorded here only so the
two addresses are never confused mid-swap.
