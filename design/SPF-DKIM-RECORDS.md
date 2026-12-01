# SPF / DKIM for phext.tech — records for Will to publish (EE 1413)

Will's direction (EE ~1409): "let's get SPF/DKIM setup for
phext.tech". Everything server-side is DONE and deployed (below).
The only remaining step is Will's: add the three TXT records in
this file at the phext.tech DNS host, then say so — the flip and
the verification commands are at the end, ready to run.

## The records (paste exactly)

### 1. SPF — host: phext.tech (the root, "@"), type TXT

```
v=spf1 ip4:44.248.235.76 ~all
```

### 2. DKIM — host: nf1._domainkey.phext.tech, type TXT

One string (most DNS hosts accept it and split automatically):

```
v=DKIM1; k=rsa; p=MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEArE2g3uvY5L+XhCM7Z0zjWi5SlwiJ2vU/RO5rHzdOpfurWvzk7TtOM+lhz5QKVapXIl4yDFUfjf+47Y/cbU6PpHk5hMiT+rTGWAyB30LPkmiuODA8re2vGbz8cCDGZzRi3p9AzliKUigECnKvUXglNpQpWA3uDqcVo60nn4Ri2qvLannqVCwNIoW8JQYE01fswET9AO/Q4fwEdry4R/utYSLZx93WNqsqTlfeS6XIWbjQA096xeUiEGzFdenMOP7/nbuuTmZXBtwf9fNLv8nervWzmuBiyQS+cFDOFcykpId1P1hDt0GpCXGaHpDvjfCiYZ8Cq6S9UbslzcYOosP+fQIDAQAB
```

If the host rejects a value over 255 characters, enter the same
record as these two character-strings instead (they concatenate
to exactly the value above):

```
"v=DKIM1; k=rsa; p=MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEArE2g3uvY5L+XhCM7Z0zjWi5SlwiJ2vU/RO5rHzdOpfurWvzk7TtOM+lhz5QKVapXIl4yDFUfjf+47Y/cbU6PpHk5hMiT+rTGWAyB30LPkmiuODA8re2vGbz8cCDGZzRi3p9AzliKUigECnKvUXglNpQpWA3uDqcVo60nn4Ri2qvLannqVCwNIoW8JQYE01fsw" "ET9AO/Q4fwEdry4R/utYSLZx93WNqsqTlfeS6XIWbjQA096xeUiEGzFdenMOP7/nbuuTmZXBtwf9fNLv8nervWzmuBiyQS+cFDOFcykpId1P1hDt0GpCXGaHpDvjfCiYZ8Cq6S9UbslzcYOosP+fQIDAQAB"
```

### 3. DMARC — host: _dmarc.phext.tech, type TXT (OPTIONAL starter)

```
v=DMARC1; p=none
```

p=none is monitor-only: nothing is rejected, and alignment data
starts accumulating so a later tightening (quarantine/reject) is
an informed step. No rua report address is included — no mailbox
exists to receive reports today.

## What was verified about the sending path

- The only sender as @phext.tech in the record is the Nova Fox
  gateway on awsbox: From `Nova Fox <giveaway@phext.tech>`
  (the code default; gateway.env does not override it), envelope
  sender giveaway@phext.tech, direct MX delivery from awsbox.
  No MTA or other mail service runs on awsbox; phext.tech SSO
  brokers GitHub/Google/X logins and sends no mail of its own.
- Egress: the box's public IPv4, verified from the box itself
  (EC2 instance metadata): 44.248.235.76. That is the address
  receiving MX hosts see, and the only address in the SPF record.
- SPF ends `~all` (softfail) for the rollout: the verified
  sender passes either way, and an as-yet-unrecorded legitimate
  sender is not hard-failed on day one. Tighten to `-all` after
  the verification below passes and you're sure nothing else
  sends as phext.tech.

## What was built and deployed (EE 1413)

- DKIM keypair generated ON awsbox: RSA 2048, selector `nf1`.
  Private key: ~/nova-phox/dkim-nf1.pem (mode 0600) — it has
  never left the box and appears in no document. The `p=` value
  above is the public half, public by design.
- The gateway mailer now DKIM-signs (RFC 6376, relaxed/relaxed,
  rsa-sha256; headers from/to/subject/date/message-id/
  mime-version/content-type; a Message-ID header was added —
  channel mail had none). Signing uses the Python `cryptography`
  library present on awsbox, with an openssl-subprocess fallback.
  ALL gateway mail is signed by the one code path (giveaway
  approvals, claimant keys, denial notes).
- Config lives in ~/nova-phox/gateway.env:
  NP_DKIM_ENABLED=0, NP_DKIM_SELECTOR=nf1, NP_DKIM_DOMAIN=
  phext.tech, NP_DKIM_KEY_FILE=/home/wbic16/nova-phox/dkim-nf1.pem.
- gateway.py sha256: c1ca7d1f5141d0d67cb30077dcf37ced71aad0eba2715587a6e87ba8c1aa30fe
  (EE 1403 giveaway build) -> fd4d9c06f54525215862eaadeb66c22d77a643960eeb4b8a102abfb61e2f8207.
  On-box backup: gateway.py.bak-ee1412-dkim. Service restarted;
  health ok on-box and via phext.tech; giveaway state open
  0/100; unauthenticated POST /api/v2/xfactor -> 401 both ways.
- Tests: backend suites 47/47 (test_giveaway 8, test_gateway 14,
  test_collect 12, test_xfactor 13). DKIM proven twice: a local
  sign/verify self-test (independent verifier + openssl), and an
  on-box scratch-port pre-flight with signing enabled — the
  spooled approval message's signature verifies against the
  public key above (bh match, RSA Verified OK). Scratch state
  was removed; the live service was never exposed to test mail.

## Signing is deployed DISABLED — on purpose

NP_DKIM_ENABLED=0 today. A DKIM signature whose key is not yet
in DNS reads as INVALID at strict receivers — worse than the
current unsigned state. The flip is one line, after the records
are live:

```
# on awsbox
sed -i 's/^NP_DKIM_ENABLED=0/NP_DKIM_ENABLED=1/' ~/nova-phox/gateway.env
systemctl --user restart nova-phox-api.service
```

Tell Penelope the records are in and she runs the flip +
verification, or run it yourself — either way, verify after.

## Verification (run AFTER the records are published)

DNS answers must be read from a ranch node — this VM's resolver
returns fake IPs and proves nothing:

```
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh rock-mountain dig +short TXT phext.tech
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh rock-mountain dig +short TXT nf1._domainkey.phext.tech
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh rock-mountain dig +short TXT _dmarc.phext.tech
```

Expected: the SPF line from §1; the DKIM `p=` value from §2
(possibly shown as two quoted strings — that is the same
record); the DMARC line from §3 if added.

Then the live mail check: after the flip, any channel message
landing in a Gmail inbox (the approval mail in Will's mailbox,
or a claimant key mail) — open it, "Show original", and read
Authentication-Results: it should say `spf=pass` with
smtp.mailfrom=phext.tech and `dkim=pass` with
header.d=phext.tech.
