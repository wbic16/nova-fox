#!/usr/bin/env python3
"""nova-phox-gateway — the Nova Phox backend surface for phext.tech.

Will's rulings (2026-11-22): phext.tech is the backend for Nova
Phox's world state; saving requires login, or a local copy. Reads
are public; writes require a phext.tech login.

What this is: a thin, stdlib-only gateway in front of a dedicated
SQ host instance that holds the single phext `nova-phox-world`.
SQ's native REST (/api/v2: version/toc/select/insert, Bearer-key
auth) matches the game client's contract, but SQ's key cannot be
given to a browser (whoever holds it can write). So the key stays
here, server-side, and the gateway enforces the login rule:

  GET  /api/v2/version   public  -> SQ version
  GET  /api/v2/toc       public  -> SQ toc (nova-phox-world only)
  GET  /api/v2/select    public  -> SQ select (nova-phox-world only)
  POST /api/v2/insert    LOGIN   -> SQ insert, needs a game token
  POST /api/v2/collect   LOGIN   -> collectibles check-and-set (EE 1325)
  POST /api/v2/xfactor   LOGIN   -> X-factor grant check-and-set (EE 1339;
                                    anytime claim + claimable read, EE ~1402)
  POST /api/v2/license-session  -> license validation on connect
  GET  /api/game-login   the token hand-off (below)
  GET  /api/v2/health    gateway + SQ liveness
  GET  /api/v2/giveaway  public  -> the giveaway claim page (EE ~1404)
  POST /api/v2/giveaway  public  -> a giveaway claim (Will approves by email)
  GET  /api/v2/giveaway/state    -> channel counts (no personal data)
  GET  /api/v2/giveaway/uptake   -> the uptake funnel (counts only)
  POST /api/v2/telemetry public  -> telemetry batches (EE 1652;
                         per-IP hold, whole-batch schema refusal,
                         one scroll per batch in nova-phox-telemetry)
  GET  /api/v2/giveaway/approve|deny -> Will's signed decision links

License validation on connect (W-3, build 42): a client starting a
session may present the player's license key. The gateway validates
it — Gumroad keys against Gumroad's own /v2/licenses/verify door
(cached: 15 min for a yes, 60 s for a no), gift keys (NFG-…) against
the economy ledger scroll, judged exactly as the game judges them
(issued? redeemed? by whom?) — and answers the session's paid
state. The check is READ-ONLY: it writes nothing to any scroll,
grants no persistent entitlement (the in-game redemption still
writes the gift-redeemed line and the purchase claim, exactly
once), and NEVER gates entry: no key, or a key that does not
validate, still gets a full free session. Validation confers paid
state on the session; it is not a door lock.

The hand-off (no parallel accounts — identity IS the phext.tech
session): the game sends the player, top-level, to
  https://phext.tech/api/game-login?back=https://fox.phext.io/
The gateway asks phext-edit's own /api/session (the player's
Cookie forwarded server-side) who is signed in. If nobody is, it
redirects to phext.tech's front page carrying ?next= back here,
so the platform's own sign-in (Google / X today; GitHub when
configured) completes first. If somebody is, it mints a signed,
30-day, game-scoped token and redirects back to the game with
the token in the URL fragment (fragments never reach servers or
logs). The game stores it and sends it as `Authorization: Bearer`
on inserts. Tokens are HMAC-SHA256 over a secret that never
leaves this host's nova-phox directory (mode 0600).

Insert bodies gain a trailing newline when missing: SQ appends
raw bytes, and the shared scrolls are line-oriented (one
inscription per line, one standing per line).

Config (environment, set by the systemd unit):
  NP_PORT         listen port            (default 18942)
  NP_SQ_BASE      SQ base URL            (default http://127.0.0.1:18941)
  NP_SQ_KEY_FILE  file holding the SQ key
  NP_SECRET_FILE  file holding the token HMAC secret
  NP_PHEXT        the one phext served   (default nova-phox-world)
  NP_SESSION_URL  phext-edit session URL (default http://127.0.0.1:8080/api/session)
  NP_GAME_ORIGIN  the game's origin      (default https://fox.phext.io)
  NP_PUBLIC_BASE  public platform base   (default https://phext.tech)
  NP_GUMROAD_VERIFY_URL  Gumroad's license door
                  (default https://api.gumroad.com/v2/licenses/verify)
  NP_GUMROAD_PRODUCT     the Gumroad product permalink (default nova-fox)
  NP_GIVEAWAY_FILE       giveaway claims state file (operational record)
  NP_GIVEAWAY_CAP        approved-grant cap for the channel (default 100)
  NP_GIVEAWAY_APPROVAL_EMAIL  where approval requests go (server-side only)
  NP_GIVEAWAY_FROM       From: identity for channel mail
  NP_MAIL_CLAIM_PER_IP_HOUR  claims per source IP per hour that may
                         generate mail (default 3); past the allowance
                         the IP is HELD and generates no mail
  NP_MAIL_HOLD_SECONDS   hold length once the allowance is spent
                         (default 3600 = 1 hour)
  NP_MAIL_GLOBAL_PER_HOUR  aggregate ceiling on generated mail per
                         hour across all source IPs (default 60)
  NP_MAIL_RATE_FILE      durable rate/hold state file (operational
                         record, mode 0600; default mail-rate.json
                         beside this file) — holds survive restarts
  NP_GIVEAWAY_MAIL_MODE  mx | smtp | file (default mx; file = spool dir,
                         also the failure fallback for the other two)
  NP_GIVEAWAY_MAIL_DIR   the mail spool directory (file mode / fallback)
  NP_SMTP_HOST / NP_SMTP_PORT / NP_SMTP_USER / NP_SMTP_PASS_FILE
                         submission settings for NP_GIVEAWAY_MAIL_MODE=smtp
  NP_DKIM_ENABLED        1 = DKIM-sign all channel mail (default 0; stays
                         off until the DKIM key is published in DNS — a
                         signature with no published key reads INVALID at
                         strict receivers, worse than no signature)
  NP_DKIM_SELECTOR       DKIM selector (default nf1)
  NP_DKIM_DOMAIN         DKIM signing domain (default phext.tech)
  NP_DKIM_KEY_FILE       RSA private key PEM, mode 0600, server-side only
                         (default dkim-nf1.pem beside this file)
  NP_MAIL_EHLO           hostname presented at SMTP EHLO (default
                         phext.tech; was socket.getfqdn() — the box's
                         tailnet name — until EE 1620's spam-placement
                         diagnosis; becomes mail.phext.tech once its
                         A record + the Elastic IP PTR land)
"""

import base64
import hashlib
import hmac
import html
import json
import os
import re
import secrets
import smtplib
import socket
import struct
import subprocess
import sys
import threading
import time
import urllib.request
import urllib.error
import urllib.parse
from email.utils import formatdate
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlparse, parse_qs, quote

PORT = int(os.environ.get("NP_PORT", "18942"))
SQ_BASE = os.environ.get("NP_SQ_BASE", "http://127.0.0.1:18941").rstrip("/")
PHEXT = os.environ.get("NP_PHEXT", "nova-phox-world")
SESSION_URL = os.environ.get("NP_SESSION_URL", "http://127.0.0.1:8080/api/session")
GAME_ORIGIN = os.environ.get("NP_GAME_ORIGIN", "https://fox.phext.io")
PUBLIC_BASE = os.environ.get("NP_PUBLIC_BASE", "https://phext.tech").rstrip("/")
TOKEN_TTL = 30 * 24 * 3600  # 30 days
MAX_BODY = 65536
COORD_RE = re.compile(r"^\d{1,3}\.\d{1,3}\.\d{1,3}/\d{1,3}\.\d{1,3}\.\d{1,3}/\d{1,3}\.\d{1,3}\.\d{1,3}$")


def read_secret(path_env):
    path = os.environ.get(path_env, "")
    if not path:
        return ""
    try:
        with open(path, "r", encoding="utf-8") as f:
            return f.read().strip()
    except OSError:
        return ""


SQ_KEY = read_secret("NP_SQ_KEY_FILE")
TOKEN_SECRET = read_secret("NP_SECRET_FILE")


def log(msg):
    sys.stderr.write("[nova-phox-gateway] %s %s\n" % (time.strftime("%Y-%m-%dT%H:%M:%S"), msg))
    sys.stderr.flush()


# ---------- tokens -----------------------------------------------------------

def b64u(data: bytes) -> str:
    return base64.urlsafe_b64encode(data).decode("ascii").rstrip("=")


def b64u_decode(s: str) -> bytes:
    return base64.urlsafe_b64decode(s + "=" * (-len(s) % 4))


def mint_token(sub: str, name: str) -> str:
    payload = {"sub": sub, "name": name, "iat": int(time.time()),
               "exp": int(time.time()) + TOKEN_TTL}
    body = b64u(json.dumps(payload, separators=(",", ":")).encode("utf-8"))
    sig = hmac.new(TOKEN_SECRET.encode("utf-8"), ("npt1." + body).encode("ascii"),
                   hashlib.sha256).digest()
    return "npt1." + body + "." + b64u(sig)


def check_token(token: str):
    """Return the payload dict for a valid token, else None."""
    if not token or not TOKEN_SECRET:
        return None
    parts = token.split(".")
    if len(parts) != 3 or parts[0] != "npt1":
        return None
    body, sig = parts[1], parts[2]
    expect = b64u(hmac.new(TOKEN_SECRET.encode("utf-8"), ("npt1." + body).encode("ascii"),
                           hashlib.sha256).digest())
    if not hmac.compare_digest(sig, expect):
        return None
    try:
        payload = json.loads(b64u_decode(body).decode("utf-8"))
    except Exception:
        return None
    if int(payload.get("exp", 0)) < int(time.time()):
        return None
    if not payload.get("sub"):
        return None
    return payload


# ---------- upstream helpers ---------------------------------------------------

def sq_request(method: str, path: str, body: bytes = None):
    """Call the SQ host with the server-side key. Returns (status, bytes)."""
    req = urllib.request.Request(SQ_BASE + path, method=method, data=body)
    req.add_header("Authorization", "Bearer " + SQ_KEY)
    if body is not None:
        req.add_header("Content-Type", "text/plain; charset=utf-8")
    try:
        with urllib.request.urlopen(req, timeout=5) as r:
            return r.status, r.read()
    except urllib.error.HTTPError as e:
        return e.code, e.read()
    except Exception as e:
        log("SQ upstream error: %r" % (e,))
        return 502, b'{"ok":false,"error":"chart store unreachable"}'


def session_lookup(cookie_header: str):
    """Ask phext-edit who this cookie belongs to. Returns dict or None."""
    req = urllib.request.Request(SESSION_URL, method="GET")
    if cookie_header:
        req.add_header("Cookie", cookie_header)
    try:
        with urllib.request.urlopen(req, timeout=5) as r:
            return json.loads(r.read().decode("utf-8"))
    except Exception as e:
        log("session lookup error: %r" % (e,))
        return None


# ---------- license validation on connect (W-3) --------------------------------
# Semantics mirror the game's own doors (economy.js, S-2 verified):
# a Gumroad key is judged by Gumroad's verify door (refunded /
# chargebacked / disputed purchases no longer open the door); a gift
# key is judged by the economy ledger — its hash (FNV-1a-64 of the
# upper-cased key, the game's own commitment) must stand issued, and
# a redemption by another fox spends it. Validation is read-only and
# never gates entry: every answer is HTTP 200 with paid true/false,
# because a free session is a full session.

GUMROAD_VERIFY_URL = os.environ.get(
    "NP_GUMROAD_VERIFY_URL", "https://api.gumroad.com/v2/licenses/verify")
GUMROAD_PRODUCT = os.environ.get("NP_GUMROAD_PRODUCT", "nova-fox")
ECO_COORD = "1.1.1/1.1.4/1.1.1"  # the economy ledger scroll (D12)
GIFT_RE = re.compile(r"^NFG-([A-Z2-7]{4}-){3}[A-Z2-7]{4}$")
LICENSE_CACHE_OK = 900    # a Gumroad yes is cached 15 minutes
LICENSE_CACHE_NO = 60     # a Gumroad no is cached 60 seconds
_license_cache = {}       # sha256(normalized key) -> (expires, answer)


def fnv1a64hex(s: str) -> str:
    """FNV-1a 64-bit, byte-for-byte the game's giftKeyHash (economy.js).

    Keys are ASCII (base32 + dashes), so a Python code point is the
    UTF-16 code unit the JS side hashes.
    """
    h = 0xcbf29ce484222325
    for ch in s:
        h ^= ord(ch)
        h = (h * 0x100000001b3) & 0xFFFFFFFFFFFFFFFF
    return format(h, "016x")


def gift_key_hash(key: str) -> str:
    return fnv1a64hex(key.strip().upper())


def parse_eco_ledger(text: str):
    """(issued, redeemed): hash -> giver name, hash -> redeemer name."""
    issued, redeemed = {}, {}
    for ln in (text or "").split("\n"):
        p = ln.split("|")
        if p[0] == "gift-issued" and len(p) > 1 and p[1]:
            issued[p[1]] = p[2] if len(p) > 2 else ""
        elif p[0] == "gift-redeemed" and len(p) > 1 and p[1]:
            redeemed[p[1]] = p[2] if len(p) > 2 else ""
    return issued, redeemed


def gumroad_verify(key: str):
    """Ask Gumroad's door about a key. Returns an answer dict."""
    body = urllib.parse.urlencode({
        "product_permalink": GUMROAD_PRODUCT,
        "license_key": key,
        "increment_uses_count": "false",
    }).encode("utf-8")
    req = urllib.request.Request(GUMROAD_VERIFY_URL, data=body, method="POST")
    req.add_header("Content-Type", "application/x-www-form-urlencoded")
    try:
        with urllib.request.urlopen(req, timeout=8) as r:
            data = json.loads(r.read().decode("utf-8"))
    except urllib.error.HTTPError as e:
        # Gumroad answers a bad key with 404 + a JSON verdict; that
        # verdict is the answer, not a transport failure.
        try:
            data = json.loads(e.read().decode("utf-8"))
        except Exception:
            return {"paid": False, "source": None, "reason": "offline",
                    "message": "Gumroad's license door did not answer; the session stays free and the key can be presented again."}
    except Exception as e:
        log("gumroad verify error: %r" % (e,))
        return {"paid": False, "source": None, "reason": "offline",
                "message": "Gumroad's license door did not answer; the session stays free and the key can be presented again."}
    if not isinstance(data, dict) or data.get("success") is not True:
        msg = (data.get("message") if isinstance(data, dict) else None) \
            or "Gumroad doesn't know that key for Nova Fox."
        return {"paid": False, "source": None, "reason": "rejected", "message": msg}
    p = data.get("purchase") or {}
    if p.get("refunded") or p.get("chargebacked") or p.get("disputed"):
        return {"paid": False, "source": None, "reason": "refunded",
                "message": "That purchase was refunded or charged back, so its key no longer opens the door."}
    return {"paid": True, "source": "gumroad", "reason": None,
            "message": "Gumroad confirms this key; the session stands paid."}


def validate_license(key: str, name: str):
    """The connect-time check. Returns an answer dict; never raises."""
    key = (key or "").strip()
    if not key:
        return {"paid": False, "source": None, "reason": "none",
                "message": "No key presented; the session stands free, and the game is whole."}
    if GIFT_RE.match(key.upper()):
        status, body = sq_request(
            "GET", "/api/v2/select?p=%s&c=%s" % (PHEXT, ECO_COORD))
        if status != 200:
            return {"paid": False, "source": None, "reason": "offline",
                    "message": "The shared chart did not answer; the session stays free and the key can be presented again."}
        issued, redeemed = parse_eco_ledger(body.decode("utf-8", "replace"))
        h = gift_key_hash(key)
        if h not in issued:
            return {"paid": False, "source": None, "reason": "unknown",
                    "message": "The shared map has no record of that gift key — it was never issued, or hasn't landed yet."}
        if h in redeemed and redeemed[h] != (name or ""):
            return {"paid": False, "source": None, "reason": "spent",
                    "message": "That gift key has already been spent — a gift opens one door, once."}
        return {"paid": True, "source": "gift", "reason": None,
                "message": "The gift key is good; the session stands paid."}
    # Gumroad keys: cached, because the door is a third party's.
    cache_key = hashlib.sha256(key.encode("utf-8")).hexdigest()
    now = time.time()
    hit = _license_cache.get(cache_key)
    if hit and hit[0] > now:
        return dict(hit[1])
    answer = gumroad_verify(key)
    ttl = LICENSE_CACHE_OK if answer.get("paid") else LICENSE_CACHE_NO
    if answer.get("reason") != "offline":
        _license_cache[cache_key] = (now + ttl, dict(answer))
    return answer


# ---------- collectibles: exactly-once collection (EE 1325) ---------------------
# Design of record: COLLECTIBLES-DESIGN.md section 3. One collection
# scroll per user, keyed by the SSO/license identity in the game
# token's `sub`. POST /api/v2/collect performs a check-and-set
# against that scroll: an existing grant returns `already-home`
# with the original EE and writes NOTHING; no grant appends the
# grant line and returns it. Offline meetings post on reconnect
# with "queued": true and receive their EE at landing time (here).
#
# Per-user scroll coordinate derivation (deterministic, wide):
#   h = FNV-1a-64 over the UTF-8 bytes of `sub` (the house hash —
#   fnv1a64hex above hashes the same way for ASCII identities).
#   Take h as 8 big-endian bytes b0..b7 and map each byte to
#   1..256 (byte + 1, so no coordinate component is ever 0):
#       coord = "3.(b0+1).(b1+1)/(b2+1).(b3+1).(b4+1)/(b5+1).(b6+1).(b7+1)"
#   The leading 3 puts every collection scroll in volume 3, a band
#   no existing scroll uses (existing usage: the 1.1.1/1.1.1-1.1.6
#   row and the registry records at 1.1.1/1.2.1/<k>), so a
#   collection scroll can never collide with world/ledger/registry
#   content. Distinct identities get distinct scrolls unless their
#   64-bit FNV-1a hashes collide (2^-64-class event).
#
# Scroll shape:
#   line 1:  collection-of|<sub>            (identity header)
#   grants:  collected|<character id>|<realm>|<EE at landing>
# The collect path verifies the header matches the caller before
# trusting any grant in the scroll; a mismatch is refused and
# nothing is ever written to a mismatched scroll.
#
# Atomicity, stated plainly: SQ's REST surface has no multi-op
# transaction, so the design's "one SQ transaction" is realized
# here as a single-process lock — this gateway is one
# ThreadingHTTPServer process, and _collect_lock serializes the
# whole select-check-insert sequence for every collect, so two
# collects in this process cannot interleave. No stronger
# atomicity is claimed.

REGISTRY_COORD = "1.1.1/1.1.6/1.1.1"  # registry INDEX scroll
EPOCH_BASE = 1795327200  # EE 1 = 2026-11-22 00:00:00 CST
EPOCH_LEN = 420          # 7 minutes
_collect_lock = threading.Lock()
_registry_cache = {"expires": 0.0, "entries": {}}
REGISTRY_CACHE_TTL = 30  # seconds; a collect for an unlisted id is refused


def current_ee(now=None):
    """The Exocortical Epoch at `now` (unix seconds; default: now)."""
    if now is None:
        now = time.time()
    return int((now - EPOCH_BASE) // EPOCH_LEN) + 1


def fnv1a64_bytes(data: bytes) -> int:
    h = 0xcbf29ce484222325
    for b in data:
        h ^= b
        h = (h * 0x100000001b3) & 0xFFFFFFFFFFFFFFFF
    return h


def collection_coord(sub: str) -> str:
    """The per-user collection scroll coordinate for identity `sub`."""
    h = fnv1a64_bytes((sub or "").encode("utf-8"))
    parts = [3] + [b + 1 for b in h.to_bytes(8, "big")]
    return "%d.%d.%d/%d.%d.%d/%d.%d.%d" % tuple(parts)


def parse_registry_index(text: str):
    """INDEX text -> {character id: {"realm":…, "coord":…, "k":…}}.

    Lines: entry|<k>|<id>|<record coordinate>|<realm>
    """
    entries = {}
    for ln in (text or "").split("\n"):
        p = ln.split("|")
        if p[0] == "entry" and len(p) >= 5 and p[2]:
            entries[p[2]] = {"k": p[1], "coord": p[3], "realm": p[4]}
    return entries


def registry_entries():
    """The registry INDEX, briefly cached. None when SQ won't answer."""
    now = time.time()
    if _registry_cache["entries"] and _registry_cache["expires"] > now:
        return _registry_cache["entries"]
    status, body = sq_request(
        "GET", "/api/v2/select?p=%s&c=%s" % (PHEXT, REGISTRY_COORD))
    if status != 200:
        return None
    entries = parse_registry_index(body.decode("utf-8", "replace"))
    _registry_cache["entries"] = entries
    _registry_cache["expires"] = now + REGISTRY_CACHE_TTL
    return entries


def parse_collection(text: str, sub: str):
    """(grants, header_ok): grants maps character id -> landing EE.

    header_ok is False when the scroll is non-empty but its first
    line is not this caller's identity header — such a scroll is
    never trusted and never written.
    """
    lines = [ln for ln in (text or "").split("\n") if ln != ""]
    if not lines:
        return {}, True
    if lines[0] != "collection-of|" + sub:
        return {}, False
    grants = {}
    for ln in lines[1:]:
        p = ln.split("|")
        if p[0] == "collected" and len(p) >= 4 and p[1]:
            try:
                grants[p[1]] = int(p[3])
            except ValueError:
                grants[p[1]] = p[3]
    return grants, True


# ---------- X factor: mutual grant, exactly once (EE 1339) ----------------------
# Design of record: X-FACTOR-DESIGN.md sections 2-5, as ruled by Will
# at EE 1339 (Rulings addendum in the design doc):
#   D-1  activation_set = all placed people, including current
#        exiles — exile status NEVER excludes (the registry's policy
#        line records this; matching never consults any exile field).
#   D-2  OG = strict mutual whose first_contact is prior to
#        2025-01-01 (the registry import applied the cut; this
#        gateway only reads the registry's og flag).
#   D-3  (open) unknown-era rows carry og: unknown-era — they match
#        and receive the mutual grant; halo/multiplier stay at the
#        non-OG values because the tier is unresolved.
#   D-4  (open) AI-buddy entitlement is NOT addressed by the grant
#        record — the record below carries no buddy field at all.
#   D-5  credit_multiplier is 2 for OG, 1 otherwise; the economy's
#        read points (generator accrual + daily prize) are game-tree
#        surfaces, not this gateway's.
#   D-6  X-login only: only an identity asserted through the SSO-X
#        session can activate; this endpoint requires the game token
#        (a phext.tech login) AND the X identity fields the SSO-X
#        session asserts (account_id + handle in the request body).
#   D-7  (open) the claims report path is NOT built (design states
#        no default; a no-match writes nothing, anywhere).
#   D-8  the welcome text below is DRAFT (Will's word pending) and
#        is marked DRAFT in every response that carries it.
#   D-9  Orai is one deduped registry row, grantable like any
#        placed person.
#
# COORDINATE DEVIATION (recorded, not smoothed): the design named
# the mutual registry 1.1.1/1.1.5/1.1.1, but that scroll holds live
# forms data on the live surface; the registry import landed at the
# genuinely next free coordinate, 1.1.1/1.1.7/1.1.1 (EE 1339).
#
# Match order (design section 2): accountId first (stable across
# handle changes), current handle second (case-insensitive). A
# handle hit teaches the row its accountId; an accountId hit whose
# presented handle differs from the archived handle updates the
# row's handle — both recorded as a `learned|` line appended to the
# registry scroll with the EE, under the same lock.
#
# Grant record (design section 3 — a grant is NOT a sale), written
# once to the purchase record (1.1.1/1.1.3/1.1.1) with a mirror line
# in the ledger (1.1.1/1.1.4/1.1.1):
#   x-factor-grant|<account_id>|<handle_at_grant>|og:<true|false|
#   unknown-era>|price:0|revenue:0|ee:<EE>|via:sso-x-login|
#   registry:1.1.1/1.1.7/1.1.1
# Sales counts filter gumroad-sale records ONLY; the response's
# sales_count / sales_revenue / granted_count read-back is computed
# from the purchase record at call time so the separation is
# directly testable (fixture F-GAME-20).
#
# Already-granted returns already-granted and writes NOTHING. An
# already-bought mutual (an existing gumroad-sale record for the
# identity) gets NO grant record; the OG tier markers still apply.
# A non-grantable row (Will's own rows) never grants.
#
# Atomicity, stated plainly (same discipline as collect): SQ's REST
# surface has no multi-op transaction, so the check-and-set is
# realized as a single-process lock — _xfactor_lock serializes the
# whole select-check-insert sequence in this one gateway process.
# The purchase-record insert and the ledger mirror are two inserts
# under that same lock; no stronger atomicity is claimed.
#
# ANYTIME CLAIM (Will, EE ~1402, verbatim: "they can claim rewards
# anytime, not just first login"): the claim is NOT bound to the
# first login. The endpoint carries two modes on the same
# authenticated surface:
#   claim — the check-and-set above. It runs whenever an entitled
#     account invokes it, in any session: first login, a later
#     login, or any later authenticated surface. The grant line is
#     written exactly once; a repeat claim is a no-op that returns
#     the existing grant (status already-granted, the grant line
#     itself in the answer). The welcome beat fires at the claim,
#     whenever the claim happens.
#   read ("claim": false in the body) — a read-only claim check:
#     the same match and tier read-back, plus status "claimable"
#     when an entitled account's grant is still unclaimed. A read
#     writes NOTHING — no grant, no ledger mirror, no learned|
#     line; the self-healing join belongs to the claim.
# The shipped game client's login read sends no "claim" field and
# keeps its EE 1339 behaviour exactly: its call IS a claim (the
# login surface). Nobody's entitlement changes under this ruling —
# only WHEN it can be claimed.

MUTUAL_REGISTRY_COORD = "1.1.1/1.1.7/1.1.1"  # deviation: see note above
PURCHASE_COORD = "1.1.1/1.1.3/1.1.1"         # the purchase record
LEDGER_COORD = ECO_COORD                     # 1.1.1/1.1.4/1.1.1
_xfactor_lock = threading.Lock()
_mutual_cache = {"expires": 0.0, "by_id": None, "by_handle": None}
MUTUAL_CACHE_TTL = 30  # seconds

# D-8: DRAFT welcome text (design section 4) — never present as final.
WELCOME_TEXT_STATUS = "DRAFT"
WELCOME_BEAT_OG = ("There you are. You were in the sky before there "
                   "was a game — the fox kept your place. Nova Fox is "
                   "yours. It always was. And you answered back when "
                   "it was only noise. The halo is lit for you on "
                   "the wiki.")
WELCOME_BEAT = ("There you are. You were in the sky before there "
                "was a game — the fox kept your place. Nova Fox is "
                "yours. It always was.")
WELCOME_COPY_LINE = "Yours — a gift of the wavefront."


def parse_mutual_registry(text: str):
    """Registry text -> (by_id, by_handle) of row dicts.

    Rows: person|<account_id>|<handle>|<display_name>|<kind>|
    <strict_mutual>|<appear>|<first_contact>|<og>|<og_basis>|
    <placed>|<grantable>   ('-' marks an empty field)
    """
    by_id, by_handle = {}, {}
    for ln in (text or "").split("\n"):
        p = ln.split("|")
        if p[0] != "person" or len(p) < 12:
            continue
        row = {"account_id": p[1], "handle": p[2],
               "display_name": p[3], "kind": p[4],
               "strict_mutual": p[5] == "true", "appear": p[6],
               "first_contact": p[7], "og_raw": p[8],
               "og_basis": p[9], "placed": p[10] == "true",
               "grantable": p[11] == "true"}
        row["og"] = (True if p[8] == "true"
                     else "unknown-era" if p[8] == "unknown-era"
                     else False)
        if row["account_id"] != "-":
            by_id[row["account_id"]] = row
        if row["handle"] != "-":
            by_handle[row["handle"].lower()] = row
    return by_id, by_handle


def mutual_registry():
    """The mutual registry, briefly cached. (None, None) when SQ
    won't answer."""
    now = time.time()
    if _mutual_cache["by_id"] is not None \
            and _mutual_cache["expires"] > now:
        return _mutual_cache["by_id"], _mutual_cache["by_handle"]
    status, body = sq_request(
        "GET", "/api/v2/select?p=%s&c=%s" % (PHEXT, MUTUAL_REGISTRY_COORD))
    if status != 200:
        return None, None
    by_id, by_handle = parse_mutual_registry(
        body.decode("utf-8", "replace"))
    _mutual_cache["by_id"] = by_id
    _mutual_cache["by_handle"] = by_handle
    _mutual_cache["expires"] = now + MUTUAL_CACHE_TTL
    return by_id, by_handle


def parse_purchase_record(text: str):
    """(grants, sales): grants maps account_id -> grant line; sales
    is a list of (identity fields, revenue) for gumroad-sale lines.

    A line is a sale when it is a pipe line starting `gumroad-sale|`
    or a keyed line carrying `type: gumroad-sale`; its identity
    fields are its pipe fields / its account_id: and handle: values.
    Grants NEVER count as sales (design section 3, hard rule).
    """
    grants, sales = {}, []
    for ln in (text or "").split("\n"):
        if ln.startswith("x-factor-grant|"):
            p = ln.split("|")
            if len(p) > 1 and p[1]:
                grants[p[1]] = ln
            continue
        fields, revenue = None, 0
        if ln.startswith("gumroad-sale|"):
            fields = ln.split("|")
        elif "type: gumroad-sale" in ln or "type:gumroad-sale" in ln:
            fields = []
            for kv in re.split(r"[|;]", ln):
                kv = kv.strip()
                if kv.startswith(("account_id:", "account_id=")):
                    fields.append(kv.split(":", 1)[-1].split("=", 1)[-1].strip())
                elif kv.startswith(("handle:", "handle=")):
                    fields.append(kv.split(":", 1)[-1].split("=", 1)[-1].strip())
        if fields is not None:
            for f in fields:
                m = re.search(r"revenue:\s*([0-9.]+)", f) or \
                    re.search(r"revenue=([0-9.]+)", f)
                if m:
                    revenue = float(m.group(1))
            sales.append((fields, revenue))
    return grants, sales


def sale_for(sales, row):
    """True when an existing gumroad-sale record names this row's
    accountId or handle (design section 2 step 6)."""
    keys = {row["account_id"], row["handle"].lower()}
    keys.discard("-")
    for fields, _rev in sales:
        if keys & {f.lower() for f in fields}:
            return True
    return False


def tier_fields(row):
    """The session read-back tier markers for a registry row."""
    og = row["og"] if row else False
    return {"og": og,
            "halo": og is True,
            "credit_multiplier": 2 if og is True else 1}


def welcome_state(status: str, row):
    """The gateway half of the WELCOME leg (design section 4): the
    beat fires at the claim — on the granting call, whenever it
    happens (EE ~1402 anytime rule; before the ruling the design
    bound it to the granting login); the copy line is standing
    state thereafter. A claimable read carries no beat and no copy
    line: both belong to the claim itself. Text is DRAFT (D-8).
    The game-surface rendering is a later consumer leg, not this
    gateway's."""
    if row is None or status == "no-match":
        return None
    if status == "claimable":
        return {"state": "claimable", "beat": False,
                "text_status": WELCOME_TEXT_STATUS}
    if status == "granted":
        return {"state": "beat", "beat": True,
                "text_status": WELCOME_TEXT_STATUS,
                "beat_text": WELCOME_BEAT_OG if row["og"] is True
                else WELCOME_BEAT,
                "copy_line": WELCOME_COPY_LINE}
    if status in ("already-granted", "already-bought"):
        return {"state": "standing", "beat": False,
                "text_status": WELCOME_TEXT_STATUS,
                "copy_line": WELCOME_COPY_LINE}
    return None


# ---------- giveaway channel: free copies by email approval (EE ~1404) ---------
# Design of record: GIVEAWAY-DESIGN.md. Will (EE ~1404): a giveaway
# channel "like gumroad where it just goes to my email for approval.
# Allow up to 100 users to claim via that channel, then close it."
# Framing correction (Will, EE ~1405, verbatim): "no, email flow is
# just a way to bootstrap from free users and validate the thesis" —
# the channel is a BOOTSTRAP: it seeds the player base from free
# users, gated by Will's email approval, so the game's thesis can be
# validated with real players. Consequences honored here: the claim
# path is low-friction (an email address is the whole ask; no
# account, no login, no JavaScript), the approval email is Will's
# control point (one click on a signed link IS the decision), and
# the uptake record (claims, approvals, denials, keys issued,
# redemptions, first sessions) is a first-class output — one
# aggregate read at GET /api/v2/giveaway/uptake, counts only.
#
# The grant: a grant IS a license (Will, EE ~1396). On approval the
# gateway mints a key on the game's own gift-key lane — the one
# license lane a locally minted key can travel (a Gumroad-format
# key invented here would fail Gumroad's own verify door): the
# key's giftKeyHash commitment is appended to the economy ledger
# as gift-issued|<hash>|giveaway, exactly as the game issues gift
# keys, and from there the copy validates and redeems identically
# to any gifted copy (W-3 / S-2 semantics). The key itself lives
# only in the operational record below (mode 0600) so a lost email
# can be re-sent by hand; every phext carries the hash only.
#
# The cap counts APPROVED grants (a claim is not a copy given).
# At the cap the channel CLOSES: the claim page refuses new claims
# and says so, and an approval that would exceed the cap is
# refused — the 101st approval is impossible in fact.
#
# Friend codes (flagged, not decided): the EE ~1371 ruling gives
# the first 1,000 BUYERS 5 login codes each. Giveaway recipients
# are not buyers; under the narrower reading implemented here,
# giveaway grants mint NO friend codes and recipients are not
# counted as buyers. Will's ruling can change that as a config /
# registry step, not a rebuild.
#
# Privacy: claimant email addresses live only in the operational
# record (NP_GIVEAWAY_FILE, mode 0600, server-side) and in the
# mail spool on send fallback. No phext carries one. The public
# state/uptake reads carry counts only. The approval address is
# server config (NP_GIVEAWAY_APPROVAL_EMAIL) and appears in no
# document.
#
# Mail transport — the facts of the box (recon EE 1403): awsbox
# has no MTA and no SMTP configuration anywhere. The mailer
# supports mx (direct delivery to the recipient domain's MX,
# resolved by the small stdlib DNS lookup below; phext.tech
# publishes no SPF/DKIM today, so folder placement is a DNS step
# of Will's), smtp (submission via configured host, ready when
# pointed at a provider), and file (an .eml spool — the test
# transport, and the failure fallback for the other two: a failed
# send is spooled and logged, never silently lost; the claim /
# decision state is authoritative regardless of mail).
#
# Atomicity, stated plainly (same discipline as collect and
# xfactor): every claim decision runs whole under _giveaway_lock —
# state read, cap check, ledger insert, state write (temp file +
# rename). If the ledger insert fails, the claim stays pending
# and the approver sees a try-again page: no half-grants.

_HERE = os.path.dirname(os.path.abspath(__file__))
GIVEAWAY_FILE = os.environ.get(
    "NP_GIVEAWAY_FILE", os.path.join(_HERE, "giveaway-claims.json"))
GIVEAWAY_CAP = int(os.environ.get("NP_GIVEAWAY_CAP", "100"))
GIVEAWAY_APPROVAL_EMAIL = os.environ.get(
    "NP_GIVEAWAY_APPROVAL_EMAIL", "").strip()
GIVEAWAY_FROM = os.environ.get(
    "NP_GIVEAWAY_FROM", "Nova Fox <giveaway@phext.tech>")
GIVEAWAY_MAIL_MODE = os.environ.get(
    "NP_GIVEAWAY_MAIL_MODE", "mx").strip().lower()
GIVEAWAY_MAIL_DIR = os.environ.get(
    "NP_GIVEAWAY_MAIL_DIR", os.path.join(_HERE, "giveaway-mail"))
SMTP_HOST = os.environ.get("NP_SMTP_HOST", "").strip()
SMTP_PORT = int(os.environ.get("NP_SMTP_PORT", "587"))
SMTP_USER = os.environ.get("NP_SMTP_USER", "").strip()
SMTP_PASS = read_secret("NP_SMTP_PASS_FILE")
DKIM_ENABLED = os.environ.get("NP_DKIM_ENABLED", "0").strip() == "1"
DKIM_SELECTOR = os.environ.get("NP_DKIM_SELECTOR", "nf1").strip()
DKIM_DOMAIN = os.environ.get("NP_DKIM_DOMAIN", "phext.tech").strip()
DKIM_KEY_FILE = os.environ.get(
    "NP_DKIM_KEY_FILE", os.path.join(_HERE, "dkim-nf1.pem"))
MAIL_EHLO = os.environ.get("NP_MAIL_EHLO", "phext.tech").strip()
GIVEAWAY_MAX_PENDING = 1000
GIVEAWAY_GIVER = "giveaway"  # the ledger's gift-issued giver field
_giveaway_lock = threading.Lock()
_claim_rate = {}
_EMAIL_RE = re.compile(r"^[^@\s]{1,64}@[^@\s]{1,190}\.[^@\s]{2,}$")
_B32 = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567"

# -- mail rate limiting + DDoS hold (Will's general rule, EE 1619) --------------
# "ensure that all email generation is rate-limited and checks for
# DDoS attempts - any requests flowing from the same IP are held for
# a period of time to avoid spam/abuse"
# Per source IP: at most MAIL_CLAIM_PER_IP_HOUR claims per hour may
# generate mail; the next claim inside the window puts the IP on
# HOLD for MAIL_HOLD_SECONDS — held requests are refused (429) BEFORE
# any claim is recorded, so a held claim consumes no claim slot and
# none of the 100 grants, and generates NO email. Aggregate: at most
# MAIL_GLOBAL_PER_HOUR mails per hour across all IPs, enforced in
# send_mail itself so every mail path (approval, key, denial) is
# covered; mail past the ceiling is spooled to the mail dir instead
# of sent (state stays authoritative; the key/denial record is in
# the claims book, so nothing is lost). State is a durable file
# (mode 0600, atomic replace, the giveaway_save pattern) so a
# service restart does NOT reset holds or windows.
MAIL_RATE_FILE = os.environ.get(
    "NP_MAIL_RATE_FILE", os.path.join(_HERE, "mail-rate.json"))
MAIL_CLAIM_PER_IP_HOUR = int(os.environ.get("NP_MAIL_CLAIM_PER_IP_HOUR", "3"))
MAIL_HOLD_SECONDS = int(os.environ.get("NP_MAIL_HOLD_SECONDS", "3600"))
MAIL_GLOBAL_PER_HOUR = int(os.environ.get("NP_MAIL_GLOBAL_PER_HOUR", "60"))
_mail_rate_lock = threading.Lock()


def _mail_rate_load():
    try:
        with open(MAIL_RATE_FILE, "r", encoding="utf-8") as f:
            st = json.load(f)
        if isinstance(st, dict) and isinstance(st.get("ips"), dict) \
                and isinstance(st.get("global"), list):
            return st
        log("mail rate state has an unexpected shape; starting empty")
    except FileNotFoundError:
        pass
    except Exception as e:
        log("mail rate state unreadable: %r; starting empty" % (e,))
    return {"ips": {}, "global": []}


def _mail_rate_save(st):
    d = os.path.dirname(MAIL_RATE_FILE)
    if d:
        os.makedirs(d, exist_ok=True)
    tmp = MAIL_RATE_FILE + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump(st, f)
    try:
        os.chmod(tmp, 0o600)
    except OSError:
        pass
    os.replace(tmp, MAIL_RATE_FILE)


def mail_rate_reset():
    """Test seam: clear every window and hold."""
    with _mail_rate_lock:
        _mail_rate_save({"ips": {}, "global": []})
    _claim_rate.clear()


def claim_allowed(ip: str) -> bool:
    """Per-IP claim gate with hold. True = this claim may proceed
    (and generate its approval email). False = the IP is held: past
    its hourly allowance, or still inside a hold set earlier."""
    now = time.time()
    with _mail_rate_lock:
        st = _mail_rate_load()
        ent = st["ips"].get(ip) or {"hits": [], "hold_until": 0}
        if ent.get("hold_until", 0) > now:
            return False
        hits = [t for t in ent.get("hits", []) if now - t < 3600]
        if len(hits) >= MAIL_CLAIM_PER_IP_HOUR:
            ent["hits"] = hits
            ent["hold_until"] = now + MAIL_HOLD_SECONDS
            st["ips"][ip] = ent
            _mail_rate_save(st)
            log("mail rate: source %s HELD for %ds at EE %d "
                "(%d claims in the hour)" % (ip, MAIL_HOLD_SECONDS,
                                             current_ee(), len(hits)))
            return False
        hits.append(now)
        ent["hits"] = hits
        ent["hold_until"] = 0
        st["ips"][ip] = ent
        # prune idle IPs so the record stays small
        st["ips"] = {k: v for k, v in st["ips"].items()
                     if v.get("hold_until", 0) > now
                     or any(now - t < 3600 for t in v.get("hits", []))}
        _mail_rate_save(st)
        return True


def mail_global_allowed() -> bool:
    """Aggregate ceiling: True (and one slot spent) when generated
    mail is still under MAIL_GLOBAL_PER_HOUR for the trailing hour."""
    now = time.time()
    with _mail_rate_lock:
        st = _mail_rate_load()
        hits = [t for t in st.get("global", []) if now - t < 3600]
        if len(hits) >= MAIL_GLOBAL_PER_HOUR:
            st["global"] = hits
            _mail_rate_save(st)
            log("mail rate: GLOBAL ceiling %d/hour reached at EE %d; "
                "mail spooled, not sent" % (MAIL_GLOBAL_PER_HOUR,
                                            current_ee()))
            return False
        hits.append(now)
        st["global"] = hits
        _mail_rate_save(st)
        return True


# -- operational record --------------------------------------------------------

def giveaway_load():
    """The claims state. Missing/unreadable -> an empty record
    (an unreadable file is logged, never silently trusted)."""
    try:
        with open(GIVEAWAY_FILE, "r", encoding="utf-8") as f:
            data = json.load(f)
        if isinstance(data, dict) and isinstance(data.get("claims"), list):
            return data
        log("giveaway state has an unexpected shape; starting empty")
    except FileNotFoundError:
        pass
    except Exception as e:
        log("giveaway state unreadable: %r; starting empty" % (e,))
    return {"claims": []}


def giveaway_save(state):
    d = os.path.dirname(GIVEAWAY_FILE)
    if d:
        os.makedirs(d, exist_ok=True)
    tmp = GIVEAWAY_FILE + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump(state, f, indent=1)
    os.chmod(tmp, 0o600)
    os.replace(tmp, GIVEAWAY_FILE)


def giveaway_counts(state):
    claims = state.get("claims", [])
    return {
        "claims": len(claims),
        "pending": sum(1 for c in claims if c.get("status") == "pending"),
        "approved": sum(1 for c in claims if c.get("status") == "approved"),
        "denied": sum(1 for c in claims if c.get("status") == "denied"),
    }


def giveaway_open(counts):
    return counts["approved"] < GIVEAWAY_CAP


# -- decision links (signed, single-purpose) -----------------------------------

def giveaway_token(claim_id: str, action: str) -> str:
    payload = {"cid": claim_id, "act": action,
               "exp": int(time.time()) + 30 * 24 * 3600}
    body = b64u(json.dumps(payload, separators=(",", ":")).encode("utf-8"))
    sig = hmac.new(TOKEN_SECRET.encode("utf-8"),
                   ("gwg1." + body).encode("ascii"),
                   hashlib.sha256).digest()
    return "gwg1." + body + "." + b64u(sig)


def giveaway_check_token(token: str):
    """Return the payload dict for a valid decision token, else None."""
    if not token or not TOKEN_SECRET:
        return None
    parts = token.split(".")
    if len(parts) != 3 or parts[0] != "gwg1":
        return None
    body, sig = parts[1], parts[2]
    expect = b64u(hmac.new(TOKEN_SECRET.encode("utf-8"),
                           ("gwg1." + body).encode("ascii"),
                           hashlib.sha256).digest())
    if not hmac.compare_digest(sig, expect):
        return None
    try:
        payload = json.loads(b64u_decode(body).decode("utf-8"))
    except Exception:
        return None
    if int(payload.get("exp", 0)) < int(time.time()):
        return None
    if not payload.get("cid") or payload.get("act") not in ("approve", "deny"):
        return None
    return payload


# -- mail ------------------------------------------------------------------------

def _from_addr():
    m = re.search(r"<([^>]+)>", GIVEAWAY_FROM)
    return m.group(1) if m else GIVEAWAY_FROM.strip()


# -- DKIM (RFC 6376, relaxed/relaxed, rsa-sha256; EE 1412) ---------------------
# Signing stays OFF until NP_DKIM_ENABLED=1 — flip it only after Will
# publishes the key (see SPF-DKIM-RECORDS.md): a DKIM signature whose
# public key is not in DNS reads as invalid, not unsigned, at strict
# receivers. The private key lives server-side only (NP_DKIM_KEY_FILE,
# mode 0600, beside gateway.env) and never leaves the box. Signing is
# best-effort in the gateway's usual sense: a signing failure logs and
# the mail still goes out unsigned — state is authority, mail is
# notification.

_DKIM_SIGN_HEADERS = ("from", "to", "subject", "date", "message-id",
                      "mime-version", "content-type")
_dkim_key_cache = {}


def _dkim_relaxed_header(name: str, value: str) -> bytes:
    v = re.sub(r"[ \t]+", " ", value.replace("\r\n", " ")).strip(" \t")
    return ("%s:%s" % (name.lower(), v)).encode("utf-8")


def _dkim_relaxed_body(raw: bytes) -> bytes:
    lines = [re.sub(rb"[ \t]+", b" ", ln).rstrip(b" \t")
             for ln in raw.split(b"\r\n")]
    while lines and lines[-1] == b"":
        lines.pop()
    if not lines:
        return b""
    return b"\r\n".join(lines) + b"\r\n"


def _dkim_load_key():
    """(kind, obj) for the signing key, or None. kind "cryptography"
    carries the loaded key object; kind "openssl" carries the key path
    (the sign shells out to openssl dgst). Cached after first load."""
    if "key" in _dkim_key_cache:
        return _dkim_key_cache["key"]
    key = None
    try:
        with open(DKIM_KEY_FILE, "rb") as f:
            pem = f.read()
        try:
            from cryptography.hazmat.primitives.serialization import (
                load_pem_private_key)
            key = ("cryptography", load_pem_private_key(pem, None))
        except ImportError:
            key = ("openssl", DKIM_KEY_FILE)
    except OSError as e:
        log("DKIM key unreadable (%s): %r; mail goes unsigned"
            % (DKIM_KEY_FILE, e))
    _dkim_key_cache["key"] = key
    return key


def _dkim_rsa_sign(key, data: bytes) -> bytes:
    kind, obj = key
    if kind == "cryptography":
        from cryptography.hazmat.primitives import hashes
        from cryptography.hazmat.primitives.asymmetric import padding
        return obj.sign(data, padding.PKCS1v15(), hashes.SHA256())
    p = subprocess.run(["openssl", "dgst", "-sha256", "-sign", obj],
                       input=data, stdout=subprocess.PIPE, check=True)
    return p.stdout


def _dkim_sign(headers, raw_body: bytes) -> bytes:
    """The folded DKIM-Signature header block (CRLF-terminated), or b""
    when signing is off or unavailable. headers = [(name, value), ...]
    exactly as they will be transmitted."""
    if not DKIM_ENABLED:
        return b""
    key = _dkim_load_key()
    if key is None:
        return b""
    bh = base64.b64encode(hashlib.sha256(
        _dkim_relaxed_body(raw_body)).digest()).decode("ascii")
    by_name = {}
    for n, v in headers:
        by_name.setdefault(n.lower(), (n, v))
    h_list = [h for h in _DKIM_SIGN_HEADERS if h in by_name]
    value = ("v=1; a=rsa-sha256; c=relaxed/relaxed; d=%s; s=%s;\r\n"
             "\tt=%d; bh=%s;\r\n\th=%s;\r\n\tb="
             % (DKIM_DOMAIN, DKIM_SELECTOR, int(time.time()), bh,
                ":".join(h_list)))
    sign_data = b""
    for h in h_list:
        n, v = by_name[h]
        sign_data += _dkim_relaxed_header(n, v) + b"\r\n"
    sign_data += _dkim_relaxed_header("DKIM-Signature", value)
    try:
        sig = _dkim_rsa_sign(key, sign_data)
    except Exception as e:
        log("DKIM signing failed: %r; mail goes unsigned" % (e,))
        return b""
    b64 = base64.b64encode(sig).decode("ascii")
    folded = "\r\n\t".join(b64[i:i + 72]
                           for i in range(0, len(b64), 72))
    return ("DKIM-Signature: " + value + folded + "\r\n").encode("utf-8")


def _mail_bytes(to: str, subject: str, body: str) -> bytes:
    headers = [
        ("From", GIVEAWAY_FROM),
        ("To", to),
        ("Subject", subject),
        ("Date", formatdate(localtime=True)),
        ("Message-ID", "<%d.%s@%s>" % (int(time.time() * 1000),
                                       secrets.token_hex(8),
                                       DKIM_DOMAIN)),
        ("MIME-Version", "1.0"),
        ("Content-Type", "text/plain; charset=utf-8"),
    ]
    head = "".join("%s: %s\r\n" % kv for kv in headers) + "\r\n"
    raw_body = body.replace("\n", "\r\n").encode("utf-8")
    return _dkim_sign(headers, raw_body) + head.encode("utf-8") + raw_body


def _mail_to_file(to: str, subject: str, body: str):
    """Spool one message as an .eml file. Returns the path."""
    os.makedirs(GIVEAWAY_MAIL_DIR, exist_ok=True)
    tag = hashlib.sha256(
        ("%s|%s|%d" % (to, subject, int(time.time() * 1000))).encode("utf-8")
    ).hexdigest()[:10]
    path = os.path.join(GIVEAWAY_MAIL_DIR,
                        "%d-%s.eml" % (int(time.time() * 1000), tag))
    with open(path, "w", encoding="utf-8") as f:
        f.write(_mail_bytes(to, subject, body).decode("utf-8"))
    return path


def _dns_servers():
    try:
        with open("/etc/resolv.conf", "r", encoding="utf-8") as f:
            for ln in f:
                p = ln.split()
                if len(p) >= 2 and p[0] == "nameserver":
                    return [p[1]]
    except OSError:
        pass
    return ["1.1.1.1"]


def _dns_name(msg, off):
    """Decode a (possibly compressed) DNS name at off.
    Returns (name, offset just past the name in the original stream)."""
    labels, jumped, end = [], False, None
    while True:
        if off >= len(msg):
            raise ValueError("dns name overrun")
        n = msg[off]
        if n == 0:
            if not jumped:
                end = off + 1
            break
        if n & 0xC0 == 0xC0:
            ptr = struct.unpack(">H", msg[off:off + 2])[0] & 0x3FFF
            if not jumped:
                end = off + 2
            off, jumped = ptr, True
            continue
        labels.append(msg[off + 1:off + 1 + n].decode("ascii", "replace"))
        off += 1 + n
    return ".".join(labels), (end if end is not None else off)


def _dns_mx(domain: str):
    """[(preference, host), ...] for a domain's MX records (stdlib)."""
    tid = secrets.randbits(16)
    header = struct.pack(">HHHHHH", tid, 0x0100, 1, 0, 0, 0)
    qname = b"".join(bytes([len(p)]) + p.encode("ascii")
                     for p in domain.split(".") if p) + b"\x00"
    query = header + qname + struct.pack(">HH", 15, 1)
    sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    sock.settimeout(5)
    try:
        sock.sendto(query, (_dns_servers()[0], 53))
        msg, _addr = sock.recvfrom(4096)
    finally:
        sock.close()
    if len(msg) < 12:
        return []
    _tid, _flags, qd, an, _ns, _ar = struct.unpack(">HHHHHH", msg[:12])
    off = 12
    for _ in range(qd):
        _n, off = _dns_name(msg, off)
        off += 4
    out = []
    for _ in range(an):
        _n, off = _dns_name(msg, off)
        rtype, _cls, _ttl, rdlen = struct.unpack(">HHIH", msg[off:off + 10])
        rdata_off = off + 10
        off = rdata_off + rdlen
        if rtype == 15 and rdlen > 2:
            pref = struct.unpack(">H", msg[rdata_off:rdata_off + 2])[0]
            host, _ = _dns_name(msg, rdata_off + 2)
            if host:
                out.append((pref, host))
    return out


def _mail_via_mx(to: str, subject: str, body: str) -> bool:
    domain = to.rsplit("@", 1)[-1]
    try:
        hosts = _dns_mx(domain)
    except Exception as e:
        log("giveaway MX lookup failed for %s: %r" % (domain, e))
        hosts = []
    if not hosts:
        hosts = [(10, domain)]  # implicit MX (RFC 5321 section 5.1)
    msg = _mail_bytes(to, subject, body)
    last = None
    for _pref, host in sorted(hosts):
        for use_tls in (True, False):
            try:
                with smtplib.SMTP(host, 25, timeout=12,
                                  local_hostname=MAIL_EHLO) as s:
                    s.ehlo_or_helo_if_needed()
                    if use_tls and s.has_extn("starttls"):
                        # Opportunistic TLS (EE 1620): encrypted hop is
                        # a positive placement signal; a TLS failure
                        # retries once in plaintext on a fresh connection.
                        s.starttls()
                        s.ehlo()
                    s.sendmail(_from_addr(), [to], msg)
                return True
            except Exception as e:
                last = e
                if not use_tls:
                    break
    log("giveaway MX delivery failed for %s: %r" % (to, last))
    return False


def _mail_via_smtp(to: str, subject: str, body: str) -> bool:
    if not SMTP_HOST:
        return False
    try:
        with smtplib.SMTP(SMTP_HOST, SMTP_PORT, timeout=15,
                          local_hostname=MAIL_EHLO) as s:
            s.ehlo()
            if SMTP_PORT != 25:
                s.starttls()
                s.ehlo()
            if SMTP_USER and SMTP_PASS:
                s.login(SMTP_USER, SMTP_PASS)
            s.sendmail(_from_addr(), [to],
                       _mail_bytes(to, subject, body))
        return True
    except Exception as e:
        log("giveaway SMTP delivery failed for %s: %r" % (to, e))
        return False


def send_mail(to: str, subject: str, body: str) -> bool:
    """Deliver one channel message. Returns True when the configured
    transport accepted it. A failed mx/smtp send is spooled to the
    file dir and logged — the message is never silently lost, and
    the claim/decision state stands regardless (state is authority;
    mail is notification)."""
    if not to:
        log("giveaway mail with no recipient (%s) spooled" % subject)
        _mail_to_file("undeliverable", subject, body)
        return False
    if not mail_global_allowed():
        path = _mail_to_file(to, subject, body)
        log("giveaway mail to %s spooled at %s (global ceiling)"
            % (to, path))
        return False
    if GIVEAWAY_MAIL_MODE == "file":
        _mail_to_file(to, subject, body)
        return True
    ok = (_mail_via_smtp(to, subject, body)
          if GIVEAWAY_MAIL_MODE == "smtp"
          else _mail_via_mx(to, subject, body))
    if not ok:
        path = _mail_to_file(to, subject, body)
        log("giveaway mail to %s spooled at %s after transport failure"
            % (to, path))
    return ok


# -- the grant -------------------------------------------------------------------

def mint_giveaway_key(issued_hashes):
    """A fresh NFG gift key whose hash stands unissued in the ledger."""
    while True:
        raw = "".join(secrets.choice(_B32) for _ in range(16))
        key = "NFG-%s-%s-%s-%s" % (raw[0:4], raw[4:8], raw[8:12], raw[12:16])
        if gift_key_hash(key) not in issued_hashes:
            return key


# -- copy (player-facing: plain words, no tech talk, age-appropriate) -----------

def _claim_page_html(counts):
    remaining = max(0, GIVEAWAY_CAP - counts["approved"])
    if giveaway_open(counts):
        state_html = (
            "<p>Will is handing out %d free copies of Nova Fox to "
            "players who ask. He reads every ask himself and answers "
            "by email. <strong>%d of %d are still to give.</strong></p>"
            % (GIVEAWAY_CAP, remaining, GIVEAWAY_CAP))
        form_html = (
            '<form method="post" action="/api/v2/giveaway">'
            '<label>Your email<br>'
            '<input type="email" name="email" required '
            'autocomplete="email"></label>'
            '<label>Your name or handle, if you like<br>'
            '<input type="text" name="name" maxlength="80"></label>'
            '<button type="submit">Ask for a copy</button></form>'
            "<p class=\"fine\">Your email is used only to answer this "
            "ask and, if Will says yes, to send your key.</p>"
            "<p class=\"fine\">Keys arrive by email — and while our "
            "mail is new, some inboxes file it under Spam or Junk. "
            "If your key isn't in your inbox, look there.</p>")
    else:
        state_html = (
            "<p><strong>All %d giveaway copies are given.</strong> "
            "The giveaway is closed — thank you for coming by.</p>"
            "<p>Nova Fox is on Gumroad whenever you'd like it.</p>"
            % GIVEAWAY_CAP)
        form_html = ""
    return _page_html("Nova Fox — free copies", state_html + form_html)


def _page_html(title, inner):
    return ("<!DOCTYPE html>\n<html lang=\"en\"><head><meta charset=\"utf-8\">\n"
            "<meta name=\"viewport\" content=\"width=device-width, "
            "initial-scale=1\">\n<title>" + html.escape(title) + "</title>\n"
            "<style>\n"
            "body{font-family:system-ui,sans-serif;margin:0;padding:2rem 1rem;"
            "background:#fff;color:#1a1a1a}\n"
            "main{max-width:34rem;margin:0 auto}\n"
            "h1{font-size:1.8rem}\n"
            "label{display:block;margin:1rem 0}\n"
            "input{width:100%;padding:.6rem;font-size:1rem;box-sizing:border-box}\n"
            "button{padding:.7rem 1.4rem;font-size:1rem;cursor:pointer}\n"
            ".fine{color:#555;font-size:.9rem}\n"
            "@media (prefers-color-scheme: dark){body{background:#111;"
            "color:#eee}.fine{color:#aaa}}\n"
            "</style></head><body><main>\n<h1>Nova Fox</h1>\n"
            + inner + "\n</main></body></html>\n").encode("utf-8")


def _approval_mail(claim, counts):
    who = claim.get("name") or "—"
    approve = "%s/api/v2/giveaway/approve?t=%s" % (
        PUBLIC_BASE, giveaway_token(claim["id"], "approve"))
    deny = "%s/api/v2/giveaway/deny?t=%s" % (
        PUBLIC_BASE, giveaway_token(claim["id"], "deny"))
    subject = "Nova Fox giveaway: new claim to approve (%d of %d given)" % (
        counts["approved"], GIVEAWAY_CAP)
    body = ("Nova Fox giveaway — a new claim is waiting for your call.\n\n"
            "This letter is from the giveaway desk at phext.tech.\n"
            "You read every ask yourself; this one is ready for a\n"
            "yes or a no.\n\n"
            "Who: %s <%s>\n"
            "When: EE %d\n"
            "Given so far: %d of %d\n\n"
            "To APPROVE — their key is sent at once:\n%s\n\n"
            "To DENY — they get a short, kind note:\n%s\n\n"
            "Opening a link IS the decision: the first one you open\n"
            "settles this claim, and each link works for this one\n"
            "claim only.\n"
            % (who, claim["email"], claim.get("claimed_ee", 0),
               counts["approved"], GIVEAWAY_CAP, approve, deny))
    return subject, body


def _key_mail(claim, key):
    name = claim.get("name") or ""
    hello = ("Hello %s," % name) if name else "Hello,"
    body = ("%s\n\n"
            "Will said yes — here is your copy of Nova Fox.\n\n"
            "Your license key:\n%s\n\n"
            "Start Nova Fox and enter this key where the game asks\n"
            "for your license key. The full game opens, and the key\n"
            "is yours to keep.\n\n"
            "One honest note: our mail is new, and some inboxes file\n"
            "it under Spam or Junk at first. If that's where this\n"
            "letter landed, marking it \"Not spam\" helps the next\n"
            "player's key arrive in their inbox.\n\n"
            "Welcome in.\n— Nova Fox\n" % (hello, key))
    return "Your Nova Fox key", body


def _deny_mail(claim):
    name = claim.get("name") or ""
    hello = ("Hello %s," % name) if name else "Hello,"
    body = ("%s\n\n"
            "Thanks for asking for a free copy of Nova Fox. This\n"
            "time we can't send one — every giveaway copy is given\n"
            "by Will's own call, and this ask didn't get a yes.\n\n"
            "Nova Fox is on Gumroad whenever you'd like it, and\n"
            "the fox thanks you for stopping by.\n\n"
            "— Nova Fox\n" % hello)
    return "Your Nova Fox giveaway ask", body


# ---------- rate limiting (inserts, per source IP) ------------------------------

_insert_log = {}
INSERT_LIMIT = 120  # per minute per IP


def insert_allowed(ip: str) -> bool:
    now = time.time()
    hits = [t for t in _insert_log.get(ip, []) if now - t < 60]
    if len(hits) >= INSERT_LIMIT:
        _insert_log[ip] = hits
        return False
    hits.append(now)
    _insert_log[ip] = hits
    return True


_license_log = {}
LICENSE_LIMIT = 60  # checks per minute per IP (the cache absorbs repeats)


def license_allowed(ip: str) -> bool:
    now = time.time()
    hits = [t for t in _license_log.get(ip, []) if now - t < 60]
    if len(hits) >= LICENSE_LIMIT:
        _license_log[ip] = hits
        return False
    hits.append(now)
    _license_log[ip] = hits
    return True



# -- telemetry (EE 1652; Will: "add telemetry while players explore
# the world so you can auto-detect problems") ------------------------------
# The game's emitter posts batched event lines here; each accepted
# batch becomes ONE scroll in the phext nova-phox-telemetry at
# 1.<buildEE>.1/1.1.1/<seq>.1.1 — the phext is the record of truth;
# the two JSON files below are operational state (rate windows and
# the per-build sequence), never the record. The lane is PUBLIC like
# the giveaway lane (derivation D-TEL-1: login-gated telemetry would
# blind us to first-run problems); abuse is bounded by the per-IP
# hold, the global ceiling, the body cap, and whole-batch schema
# refusal — an invalid batch leaves NO partial scroll. Rate state is
# a durable 0600 file (the mail-rate pattern) so restarts keep holds.
TELEMETRY_PHEXT = "nova-phox-telemetry"
TELEMETRY_RATE_FILE = os.environ.get(
    "NP_TELEMETRY_RATE_FILE", os.path.join(_HERE, "telemetry-rate.json"))
TELEMETRY_SEQ_FILE = os.environ.get(
    "NP_TELEMETRY_SEQ_FILE", os.path.join(_HERE, "telemetry-seq.json"))
TELEMETRY_PER_IP_HOUR = int(os.environ.get("NP_TELEMETRY_PER_IP_HOUR", "300"))
TELEMETRY_HOLD_SECONDS = int(os.environ.get("NP_TELEMETRY_HOLD_SECONDS", "600"))
TELEMETRY_GLOBAL_PER_HOUR = int(os.environ.get("NP_TELEMETRY_GLOBAL_PER_HOUR", "3000"))
TELEMETRY_MAX_BODY = 16384
TELEMETRY_MAX_EVENTS = 40
_telemetry_lock = threading.Lock()

# The event schema — mirrors TELEMETRY_KINDS in the game's
# telemetry.js; the two copies must move together (TELEMETRY-DESIGN).
TELEMETRY_KINDS = {
    "session": ["ee", "loader", "class", "num"],
    "realm":   ["from", "to"],
    "pos":     ["realm", "x", "y", "z"],
    "death":   ["realm", "x", "y", "z", "cause"],
    "collect": ["realm", "score"],
    "tune":    ["realm", "code"],
    "cross":   ["realm", "ok"],
    "error":   ["msg"],
    "perf":    ["realm", "frames", "p10", "p50", "p95", "long"],
    "anomaly": ["etype", "kind", "id", "realm", "x", "y", "z", "path"],
    "summary": ["events", "dropped", "batches", "emit_us", "scan_us", "dur_s"],
}
_TELEMETRY_NUMERIC = {"x", "y", "z", "score", "frames", "p10", "p50",
                      "p95", "long", "events", "dropped", "batches",
                      "emit_us", "scan_us", "dur_s", "ok", "id", "ee"}
_TELEMETRY_VALUE_CAPS = {"msg": 120, "path": 200}
_TELEMETRY_LINE_RE = re.compile(
    r"^v=1 sid=([0-9a-f]{12}) t=([0-9]{1,9}) k=([a-z-]+)((?: [a-z_][a-z0-9_]*=[^ ]*)*)$")
_TELEMETRY_VALUE_RE = re.compile(r"^[A-Za-z0-9.,_:;+\-]*$")


def telemetry_line_ok(line, sid):
    """One event line, strictly on-schema: prefix shapes, the kind's
    exact field list in order, values inside the line alphabet with
    per-field caps, numeric fields numeric."""
    if not isinstance(line, str) or len(line) > 512:
        return False
    m = _TELEMETRY_LINE_RE.match(line)
    if not m or m.group(1) != sid:
        return False
    spec = TELEMETRY_KINDS.get(m.group(3))
    if spec is None:
        return False
    parts = m.group(4).split(" ")[1:] if m.group(4) else []
    if len(parts) != len(spec):
        return False
    for token, name in zip(parts, spec):
        k, _, v = token.partition("=")
        if k != name or not _TELEMETRY_VALUE_RE.match(v):
            return False
        if len(v) > _TELEMETRY_VALUE_CAPS.get(name, 64):
            return False
        if name in _TELEMETRY_NUMERIC and name != "num":
            try:
                float(v)
            except ValueError:
                return False
    return True


def _telemetry_state_load(path, empty):
    try:
        with open(path, "r", encoding="utf-8") as f:
            st = json.load(f)
        if isinstance(st, dict):
            return st
    except FileNotFoundError:
        pass
    except Exception as e:
        log("telemetry state %s unreadable: %r; starting empty" % (path, e))
    return empty


def _telemetry_state_save(path, st):
    d = os.path.dirname(path)
    if d:
        os.makedirs(d, exist_ok=True)
    tmp = path + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump(st, f)
    try:
        os.chmod(tmp, 0o600)
    except OSError:
        pass
    os.replace(tmp, path)


def telemetry_rate_reset():
    """Test seam: clear every window and hold."""
    with _telemetry_lock:
        _telemetry_state_save(TELEMETRY_RATE_FILE, {"ips": {}, "global": []})
        _telemetry_state_save(TELEMETRY_SEQ_FILE, {})


def telemetry_allowed(ip: str) -> bool:
    """Per-IP gate with hold + global ceiling (the mail pattern).
    True spends one slot; False = held or ceiling — refused BEFORE
    anything is recorded."""
    now = time.time()
    with _telemetry_lock:
        st = _telemetry_state_load(TELEMETRY_RATE_FILE, {"ips": {}, "global": []})
        ent = st["ips"].get(ip) or {"hits": [], "hold_until": 0}
        if ent.get("hold_until", 0) > now:
            return False
        hits = [t for t in ent.get("hits", []) if now - t < 3600]
        if len(hits) >= TELEMETRY_PER_IP_HOUR:
            ent["hits"] = hits
            ent["hold_until"] = now + TELEMETRY_HOLD_SECONDS
            st["ips"][ip] = ent
            _telemetry_state_save(TELEMETRY_RATE_FILE, st)
            log("telemetry rate: source %s HELD for %ds at EE %d"
                % (ip, TELEMETRY_HOLD_SECONDS, current_ee()))
            return False
        ghits = [t for t in st.get("global", []) if now - t < 3600]
        if len(ghits) >= TELEMETRY_GLOBAL_PER_HOUR:
            st["global"] = ghits
            _telemetry_state_save(TELEMETRY_RATE_FILE, st)
            log("telemetry rate: GLOBAL ceiling %d/hour reached at EE %d"
                % (TELEMETRY_GLOBAL_PER_HOUR, current_ee()))
            return False
        hits.append(now)
        ghits.append(now)
        ent["hits"] = hits
        ent["hold_until"] = 0
        st["ips"][ip] = ent
        st["global"] = ghits
        st["ips"] = {k: v for k, v in st["ips"].items()
                     if v.get("hold_until", 0) > now
                     or any(now - t < 3600 for t in v.get("hits", []))}
        _telemetry_state_save(TELEMETRY_RATE_FILE, st)
        return True


def telemetry_next_seq(ee: int) -> int:
    """Per-build-EE scroll sequence (operational counter; the scrolls
    themselves are the record)."""
    with _telemetry_lock:
        st = _telemetry_state_load(TELEMETRY_SEQ_FILE, {})
        n = int(st.get(str(ee), 0)) + 1
        st[str(ee)] = n
        _telemetry_state_save(TELEMETRY_SEQ_FILE, st)
        return n


# ---------- HTTP handler ---------------------------------------------------------

class Handler(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def log_message(self, fmt, *args):  # keep stderr ours
        pass

    # -- response plumbing
    def source_ip(self):
        """The real source IP. nginx (the only public entry) sets
        X-Real-IP; trust it only when the direct peer is loopback
        (our own proxy) — a direct caller cannot spoof it."""
        if self.client_address[0] in ("127.0.0.1", "::1"):
            real = self.headers.get("X-Real-IP", "").strip()
            if real:
                return real
        return self.client_address[0]

    def cors(self):
        origin = self.headers.get("Origin", "")
        if origin == GAME_ORIGIN:
            self.send_header("Access-Control-Allow-Origin", GAME_ORIGIN)
            self.send_header("Vary", "Origin")

    def reply(self, status, body: bytes, ctype="text/plain; charset=utf-8"):
        self.send_response(status)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(body)))
        self.cors()
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(body)

    def reply_json(self, status, obj):
        self.reply(status, json.dumps(obj).encode("utf-8"), "application/json")

    def redirect(self, location):
        self.send_response(302)
        self.send_header("Location", location)
        self.send_header("Content-Length", "0")
        self.end_headers()

    # -- verbs
    def do_OPTIONS(self):
        u = urlparse(self.path)
        if u.path.startswith("/api/v2/"):
            self.send_response(204)
            self.cors()
            self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
            self.send_header("Access-Control-Allow-Headers", "Authorization, Content-Type")
            self.send_header("Access-Control-Max-Age", "86400")
            self.send_header("Content-Length", "0")
            self.end_headers()
        else:
            self.reply_json(404, {"ok": False, "error": "not found"})

    def do_GET(self):
        u = urlparse(self.path)
        q = parse_qs(u.query)
        if u.path == "/api/v2/health":
            status, _ = sq_request("GET", "/api/v2/version")
            return self.reply_json(200, {"ok": True, "service": "nova-phox-gateway",
                                         "phext": PHEXT, "sq": status == 200})
        if u.path == "/api/v2/version":
            status, body = sq_request("GET", "/api/v2/version")
            return self.reply(status, body)
        if u.path in ("/api/v2/toc", "/api/v2/select"):
            if q.get("p", [""])[0] != PHEXT:
                return self.reply_json(404, {"ok": False, "error": "unknown phext"})
            if u.path.endswith("select"):
                c = q.get("c", [""])[0]
                if not COORD_RE.match(c):
                    return self.reply_json(400, {"ok": False, "error": "bad coordinate"})
                status, body = sq_request("GET", "/api/v2/select?p=%s&c=%s" % (PHEXT, c))
            else:
                status, body = sq_request("GET", "/api/v2/toc?p=%s" % PHEXT)
            return self.reply(status, body)
        if u.path == "/api/game-login":
            return self.game_login(q)
        if u.path == "/api/v2/giveaway":
            return self.giveaway_page()
        if u.path == "/api/v2/giveaway/state":
            return self.giveaway_state()
        if u.path == "/api/v2/giveaway/uptake":
            return self.giveaway_uptake()
        if u.path == "/api/v2/giveaway/approve":
            return self.giveaway_decide(q, "approve")
        if u.path == "/api/v2/giveaway/deny":
            return self.giveaway_decide(q, "deny")
        return self.reply_json(404, {"ok": False, "error": "not found"})

    def do_POST(self):
        u = urlparse(self.path)
        q = parse_qs(u.query)
        if u.path == "/api/v2/giveaway":
            return self.giveaway_claim()
        if u.path == "/api/v2/license-session":
            return self.license_session()
        if u.path == "/api/v2/collect":
            return self.collect()
        if u.path == "/api/v2/xfactor":
            return self.xfactor()
        if u.path == "/api/v2/telemetry":
            return self.telemetry()
        if u.path != "/api/v2/insert":
            return self.reply_json(404, {"ok": False, "error": "not found"})
        if q.get("p", [""])[0] != PHEXT:
            return self.reply_json(404, {"ok": False, "error": "unknown phext"})
        c = q.get("c", [""])[0]
        if not COORD_RE.match(c):
            return self.reply_json(400, {"ok": False, "error": "bad coordinate"})
        auth = self.headers.get("Authorization", "")
        token = auth[7:].strip() if auth.lower().startswith("bearer ") else ""
        payload = check_token(token)
        if payload is None:
            return self.reply_json(401, {"ok": False,
                                         "error": "login required to save to the shared chart"})
        if not insert_allowed(self.source_ip()):
            return self.reply_json(429, {"ok": False, "error": "slow down"})
        try:
            length = int(self.headers.get("Content-Length", "0"))
        except ValueError:
            length = 0
        if length <= 0 or length > MAX_BODY:
            return self.reply_json(400, {"ok": False, "error": "bad body size"})
        body = self.rfile.read(length)
        if not body.endswith(b"\n"):
            body += b"\n"
        status, resp = sq_request("POST", "/api/v2/insert?p=%s&c=%s" % (PHEXT, c), body)
        if status == 200:
            log("insert %s by %s (%d bytes)" % (c, payload.get("sub", "?"), len(body)))
        return self.reply(status, resp)

    # -- telemetry batches (EE 1652)
    def telemetry(self):
        try:
            length = int(self.headers.get("Content-Length", "0"))
        except ValueError:
            length = 0
        if length <= 0 or length > TELEMETRY_MAX_BODY:
            return self.reply_json(413, {"ok": False, "error": "bad body size"})
        body = self.rfile.read(length)
        if not telemetry_allowed(self.source_ip()):
            return self.reply_json(429, {"ok": False, "error": "slow down"})
        try:
            data = json.loads(body.decode("utf-8"))
        except Exception:
            return self.reply_json(422, {"ok": False, "error": "bad envelope"})
        sid = data.get("sid") if isinstance(data, dict) else None
        ee = data.get("ee") if isinstance(data, dict) else None
        events = data.get("events") if isinstance(data, dict) else None
        if (not isinstance(data, dict) or data.get("v") != 1
                or not isinstance(sid, str)
                or not re.fullmatch(r"[0-9a-f]{12}", sid)
                or not isinstance(ee, int) or not (1 <= ee <= 999999)
                or not isinstance(events, list)
                or not (1 <= len(events) <= TELEMETRY_MAX_EVENTS)
                or any(not telemetry_line_ok(ln, sid) for ln in events)):
            return self.reply_json(422, {"ok": False, "error": "off-schema batch"})
        seq = telemetry_next_seq(ee)
        coord = "1.%d.1/1.1.1/%d.1.1" % (ee, seq)
        scroll = "batch ee=%d sid=%s n=%d recv=%d\n" % (
            ee, sid, len(events), int(time.time()))
        scroll += "\n".join(events) + "\n"
        status, _resp = sq_request(
            "POST", "/api/v2/insert?p=%s&c=%s" % (TELEMETRY_PHEXT, coord),
            scroll.encode("utf-8"))
        if status != 200:
            log("telemetry insert FAILED ee=%d seq=%d (SQ %d)" % (ee, seq, status))
            return self.reply_json(503, {"ok": False, "error": "store unavailable"})
        return self.reply_json(200, {"ok": True, "n": len(events), "seq": seq})

    # -- collectibles check-and-set (EE 1325)
    def collect(self):
        auth = self.headers.get("Authorization", "")
        token = auth[7:].strip() if auth.lower().startswith("bearer ") else ""
        payload = check_token(token)
        if payload is None:
            return self.reply_json(401, {"ok": False,
                                         "error": "login required to save to the shared chart"})
        if not insert_allowed(self.source_ip()):
            return self.reply_json(429, {"ok": False, "error": "slow down"})
        try:
            length = int(self.headers.get("Content-Length", "0"))
        except ValueError:
            length = 0
        if length <= 0 or length > MAX_BODY:
            return self.reply_json(400, {"ok": False, "error": "bad body size"})
        try:
            data = json.loads(self.rfile.read(length).decode("utf-8"))
        except Exception:
            return self.reply_json(400, {"ok": False, "error": "body must be JSON"})
        if not isinstance(data, dict):
            return self.reply_json(400, {"ok": False, "error": "body must be a JSON object"})
        character = str(data.get("character") or "").strip()
        if not character:
            return self.reply_json(400, {"ok": False, "error": "character required"})
        queued = data.get("queued") is True
        sub = payload.get("sub", "")
        # The whole check-and-set runs under one lock: select, header
        # check, grant check, insert — no other collect in this
        # process can interleave (see the collectibles section note).
        with _collect_lock:
            entries = registry_entries()
            if entries is None:
                return self.reply_json(502, {"ok": False,
                                             "error": "chart store unreachable"})
            entry = entries.get(character)
            if entry is None:
                return self.reply_json(404, {"ok": False,
                                             "error": "unknown character"})
            realm = entry["realm"]  # from the registry, never the client
            coord = collection_coord(sub)
            status, body = sq_request(
                "GET", "/api/v2/select?p=%s&c=%s" % (PHEXT, coord))
            if status == 404:
                text = ""
            elif status != 200:
                return self.reply_json(502, {"ok": False,
                                             "error": "chart store unreachable"})
            else:
                text = body.decode("utf-8", "replace")
            grants, header_ok = parse_collection(text, sub)
            if not header_ok:
                log("collect REFUSED header mismatch at %s for %s" % (coord, sub))
                return self.reply_json(403, {"ok": False,
                                             "error": "collection scroll identity mismatch"})
            if character in grants:
                answer = {"ok": True, "status": "already-home",
                          "character": character, "ee": grants[character]}
                if queued:
                    answer["queued"] = True
                return self.reply_json(200, answer)
            ee = current_ee()  # the landing EE — also for queued claims
            grant = "collected|%s|%s|%d\n" % (character, realm, ee)
            if text.strip():
                ins = grant
            else:
                ins = "collection-of|%s\n%s" % (sub, grant)
            status, _resp = sq_request(
                "POST", "/api/v2/insert?p=%s&c=%s" % (PHEXT, coord),
                ins.encode("utf-8"))
            if status != 200:
                return self.reply_json(502, {"ok": False,
                                             "error": "chart store unreachable"})
            log("collect %s -> %s by %s at EE %d%s"
                % (character, coord, sub, ee, " (queued)" if queued else ""))
            answer = {"ok": True, "status": "collected", "character": character,
                      "realm": realm, "ee": ee}
            if queued:
                answer["queued"] = True
            return self.reply_json(200, answer)

    # -- X-factor grant check-and-set (EE 1339; anytime claim EE ~1402)
    def xfactor(self):
        auth = self.headers.get("Authorization", "")
        token = auth[7:].strip() if auth.lower().startswith("bearer ") else ""
        payload = check_token(token)
        if payload is None:
            return self.reply_json(401, {"ok": False,
                                         "error": "login required to save to the shared chart"})
        if not insert_allowed(self.source_ip()):
            return self.reply_json(429, {"ok": False, "error": "slow down"})
        try:
            length = int(self.headers.get("Content-Length", "0"))
        except ValueError:
            length = 0
        if length <= 0 or length > MAX_BODY:
            return self.reply_json(400, {"ok": False, "error": "bad body size"})
        try:
            data = json.loads(self.rfile.read(length).decode("utf-8"))
        except Exception:
            return self.reply_json(400, {"ok": False, "error": "body must be JSON"})
        if not isinstance(data, dict):
            return self.reply_json(400, {"ok": False, "error": "body must be a JSON object"})
        # The X identity as asserted by the SSO-X session (design
        # section 2 step 2): accountId + current handle. Only an X
        # login carries these (D-6); a token without them cannot
        # activate anything.
        account_id = str(data.get("account_id") or "").strip()
        handle = str(data.get("handle") or "").strip().lstrip("@")
        if not account_id and not handle:
            return self.reply_json(400, {"ok": False,
                                         "error": "an X identity (account_id and/or handle) is required"})
        # EE ~1402 anytime claim: "claim": false (JSON false only)
        # makes this call a read-only claim check; "claim": true —
        # or the field absent, the shipped login read's shape —
        # performs the claim. See the X-factor section note.
        claim = data.get("claim") is not False
        # The whole check-and-set runs under one lock: registry
        # match, purchase-record check, grant insert, ledger mirror
        # — no other xfactor in this process can interleave (see the
        # X-factor section note on atomicity).
        with _xfactor_lock:
            by_id, by_handle = mutual_registry()
            if by_id is None:
                return self.reply_json(502, {"ok": False,
                                             "error": "chart store unreachable"})
            row, matched_by = None, None
            if account_id and account_id in by_id:
                row, matched_by = by_id[account_id], "account_id"
            elif handle and handle.lower() in by_handle:
                row, matched_by = by_handle[handle.lower()], "handle"
            status, body = sq_request(
                "GET", "/api/v2/select?p=%s&c=%s" % (PHEXT, PURCHASE_COORD))
            if status not in (200, 404):
                return self.reply_json(502, {"ok": False,
                                             "error": "chart store unreachable"})
            purchase_text = body.decode("utf-8", "replace") \
                if status == 200 else ""
            grants, sales = parse_purchase_record(purchase_text)
            readback = {"sales_count": len(sales),
                        "sales_revenue": sum(r for _f, r in sales),
                        "granted_count": len(grants)}
            if row is None:
                # Non-mutual / no-match: nothing changes, nothing is
                # written, no X-factor message (design section 2
                # steps 7-8; the D-7 claims path is NOT built). A
                # non-entitled account cannot claim, in either mode.
                answer = {"ok": True, "status": "no-match",
                          "og": False, "halo": False,
                          "credit_multiplier": 1, "welcome": None}
                answer.update(readback)
                return self.reply_json(200, answer)
            if not claim:
                # Read-only claim check (EE ~1402): the same match
                # and tier read-back, and NOTHING is written — no
                # grant, no mirror, no learned| line; the
                # self-healing join below belongs to the claim.
                base = {"ok": True, "account_id": row["account_id"],
                        "handle": row["handle"]}
                base.update(tier_fields(row))
                base.update(readback)
                if not row["grantable"]:
                    base["status"] = "not-grantable"
                    base["welcome"] = None
                elif row["account_id"] in grants:
                    base["status"] = "already-granted"
                    base["grant"] = grants[row["account_id"]]
                    base["welcome"] = welcome_state("already-granted",
                                                     row)
                elif sale_for(sales, row):
                    base["status"] = "already-bought"
                    base["welcome"] = welcome_state("already-bought",
                                                     row)
                else:
                    base["status"] = "claimable"
                    base["welcome"] = welcome_state("claimable", row)
                return self.reply_json(200, base)
            ee = current_ee()
            # Self-healing join (design section 2 step 3c + F-GAME-21):
            # teach the row whichever identity field the match did
            # not use, recorded with the EE as a learned| line.
            learned = None
            if matched_by == "handle" and account_id \
                    and row["account_id"] in ("-", ""):
                learned = "learned|%s|account_id:%s|ee:%d|via:xfactor-handle-match" \
                    % (handle.lower(), account_id, ee)
                row = dict(row, account_id=account_id)
            elif matched_by == "account_id" and handle \
                    and row["handle"] != "-" \
                    and handle.lower() != row["handle"].lower():
                learned = "learned|%s|handle:%s|was:%s|ee:%d|via:xfactor-id-match" \
                    % (row["account_id"], handle.lower(),
                       row["handle"], ee)
            elif matched_by == "account_id" and handle \
                    and row["handle"] == "-":
                learned = "learned|%s|handle:%s|ee:%d|via:xfactor-id-match" \
                    % (row["account_id"], handle.lower(), ee)
            if learned:
                # Update the row's field in the scroll itself (a
                # fresh select, one line replaced, whole-scroll
                # update under this same lock), then append the
                # learned| audit line carrying the EE.
                st2, body2 = sq_request(
                    "GET", "/api/v2/select?p=%s&c=%s"
                    % (PHEXT, MUTUAL_REGISTRY_COORD))
                if st2 == 200:
                    lines = body2.decode("utf-8", "replace").split("\n")
                    for i, ln in enumerate(lines):
                        p = ln.split("|")
                        if p[0] != "person" or len(p) < 12:
                            continue
                        if matched_by == "handle" \
                                and p[2].lower() == handle.lower():
                            p[1] = account_id
                        elif matched_by == "account_id" \
                                and p[1] == row["account_id"]:
                            p[2] = handle.lower()
                        else:
                            continue
                        lines[i] = "|".join(p)
                        break
                    sq_request("POST", "/api/v2/update?p=%s&c=%s"
                               % (PHEXT, MUTUAL_REGISTRY_COORD),
                               "\n".join(lines).encode("utf-8"))
                sq_request("POST", "/api/v2/insert?p=%s&c=%s"
                           % (PHEXT, MUTUAL_REGISTRY_COORD),
                           (learned + "\n").encode("utf-8"))
                _mutual_cache["by_id"] = None  # re-read next call
                _mutual_cache["expires"] = 0.0
                log("xfactor %s" % learned)
            base = {"ok": True, "account_id": row["account_id"],
                    "handle": row["handle"]}
            base.update(tier_fields(row))
            base.update(readback)
            if not row["grantable"]:
                base["status"] = "not-grantable"
                base["welcome"] = None
                return self.reply_json(200, base)
            if row["account_id"] in grants:
                # A repeat claim is a no-op that returns the
                # existing grant (EE ~1402); nothing is written.
                base["status"] = "already-granted"
                base["grant"] = grants[row["account_id"]]
                base["welcome"] = welcome_state("already-granted", row)
                return self.reply_json(200, base)
            if sale_for(sales, row):
                # Already bought: the sale stands as the copy of
                # record; NO grant record is written; the OG tier
                # markers above still apply (design section 2 step 6).
                base["status"] = "already-bought"
                base["welcome"] = welcome_state("already-bought", row)
                return self.reply_json(200, base)
            og_field = ("true" if row["og"] is True else
                        "unknown-era" if row["og"] == "unknown-era"
                        else "false")
            grant = ("x-factor-grant|%s|%s|og:%s|price:0|revenue:0|"
                     "ee:%d|via:sso-x-login|registry:%s\n"
                     % (row["account_id"],
                        handle or row["handle"], og_field, ee,
                        MUTUAL_REGISTRY_COORD))
            status, _r = sq_request(
                "POST", "/api/v2/insert?p=%s&c=%s" % (PHEXT, PURCHASE_COORD),
                grant.encode("utf-8"))
            if status != 200:
                return self.reply_json(502, {"ok": False,
                                             "error": "chart store unreachable"})
            mirror = ("x-factor-grant|%s|%s|og:%s|revenue:0|ee:%d|"
                      "via:sso-x-login\n"
                      % (row["account_id"], handle or row["handle"],
                         og_field, ee))
            status, _r = sq_request(
                "POST", "/api/v2/insert?p=%s&c=%s" % (PHEXT, LEDGER_COORD),
                mirror.encode("utf-8"))
            if status != 200:
                log("xfactor grant %s landed in purchase record but "
                    "the ledger mirror FAILED (EE %d)"
                    % (row["account_id"], ee))
                return self.reply_json(502, {"ok": False,
                                             "error": "grant landed but ledger mirror failed"})
            log("xfactor grant -> %s (%s) og=%s at EE %d"
                % (row["account_id"], handle or row["handle"],
                   og_field, ee))
            base["status"] = "granted"
            base["ee"] = ee
            base["granted_count"] = readback["granted_count"] + 1
            base["welcome"] = welcome_state("granted", row)
            return self.reply_json(200, base)

    # -- license validation on connect (W-3)
    def license_session(self):
        if not license_allowed(self.source_ip()):
            return self.reply_json(429, {"ok": False, "error": "slow down"})
        try:
            length = int(self.headers.get("Content-Length", "0"))
        except ValueError:
            length = 0
        if length <= 0 or length > MAX_BODY:
            return self.reply_json(400, {"ok": False, "error": "bad body size"})
        try:
            data = json.loads(self.rfile.read(length).decode("utf-8"))
        except Exception:
            return self.reply_json(400, {"ok": False, "error": "body must be JSON"})
        if not isinstance(data, dict):
            return self.reply_json(400, {"ok": False, "error": "body must be a JSON object"})
        # Identity, when the client carries it: the ledger's gift
        # lines are named by FOX name (the name the game writes with),
        # so the body's name — the presenting fox — wins when given;
        # a valid game token's name fills in only when the body names
        # nobody. The name only judges gift-key ownership against the
        # ledger; it gates no write and grants nothing persistent.
        name = str(data.get("name") or "")
        auth = self.headers.get("Authorization", "")
        token = auth[7:].strip() if auth.lower().startswith("bearer ") else ""
        payload = check_token(token)
        if payload is not None and not name:
            name = payload.get("name") or payload.get("sub") or ""
        answer = validate_license(str(data.get("key") or ""), name)
        answer = {"ok": True, "checked_at": int(time.time()), **answer}
        key = str(data.get("key") or "").strip()
        tag = hashlib.sha256(key.encode("utf-8")).hexdigest()[:8] if key else "-"
        log("license check by %s -> paid=%s source=%s reason=%s (key %s)"
            % (name or "anon", answer["paid"], answer["source"],
               answer["reason"], tag))
        if answer.get("paid") and answer.get("source") == "gift" and key:
            # Giveaway uptake: stamp the key's first session (the
            # first validated connect presenting it). Gateway state
            # only — no phext write, and never allowed to fail the
            # license answer it rides on.
            try:
                h = gift_key_hash(key)
                with _giveaway_lock:
                    state = giveaway_load()
                    for c in state.get("claims", []):
                        if c.get("status") == "approved" \
                                and c.get("key_hash") == h \
                                and not c.get("first_session_ee"):
                            c["first_session_ee"] = current_ee()
                            c["first_session_at"] = int(time.time())
                            giveaway_save(state)
                            log("giveaway first session for claim %s "
                                "at EE %d" % (c.get("id"),
                                              c["first_session_ee"]))
                            break
            except Exception as e:
                log("giveaway first-session stamp failed: %r" % (e,))
        return self.reply_json(200, answer)

    # -- giveaway channel (EE ~1404; design: GIVEAWAY-DESIGN.md)
    def giveaway_page(self):
        counts = giveaway_counts(giveaway_load())
        return self.reply(200, _claim_page_html(counts),
                          "text/html; charset=utf-8")

    def giveaway_state(self):
        counts = giveaway_counts(giveaway_load())
        return self.reply_json(200, {
            "ok": True, "open": giveaway_open(counts), "cap": GIVEAWAY_CAP,
            "granted": counts["approved"],
            "remaining": max(0, GIVEAWAY_CAP - counts["approved"]),
            "pending": counts["pending"]})

    def giveaway_uptake(self):
        # The thesis-validation funnel (design: the uptake record is
        # a first-class output). Counts only — no personal data.
        # Redemption is read back from the ledger itself: a giveaway
        # key stands redeemed when its hash carries a gift-redeemed
        # line, exactly as the game records it.
        state = giveaway_load()
        counts = giveaway_counts(state)
        redeemed = 0
        status, body = sq_request(
            "GET", "/api/v2/select?p=%s&c=%s" % (PHEXT, ECO_COORD))
        if status == 200:
            _issued, redeemed_map = parse_eco_ledger(
                body.decode("utf-8", "replace"))
            redeemed = sum(
                1 for c in state.get("claims", [])
                if c.get("status") == "approved"
                and c.get("key_hash") in redeemed_map)
        first_sessions = sum(
            1 for c in state.get("claims", []) if c.get("first_session_ee"))
        return self.reply_json(200, {
            "ok": True, "open": giveaway_open(counts), "cap": GIVEAWAY_CAP,
            "claims": counts["claims"], "pending": counts["pending"],
            "approved": counts["approved"], "denied": counts["denied"],
            "keys_issued": counts["approved"], "redeemed": redeemed,
            "first_sessions": first_sessions,
            "remaining": max(0, GIVEAWAY_CAP - counts["approved"])})

    def giveaway_claim(self):
        if not claim_allowed(self.source_ip()):
            return self.reply_json(429, {"ok": False, "error": "slow down"})
        try:
            length = int(self.headers.get("Content-Length", "0"))
        except ValueError:
            length = 0
        if length <= 0 or length > MAX_BODY:
            return self.reply_json(400, {"ok": False, "error": "bad body size"})
        raw = self.rfile.read(length)
        ctype = self.headers.get("Content-Type", "")
        wants_json = "application/json" in ctype or \
            "application/json" in self.headers.get("Accept", "")
        email, name = "", ""
        if "application/json" in ctype:
            try:
                data = json.loads(raw.decode("utf-8"))
            except Exception:
                return self.reply_json(400, {"ok": False,
                                             "error": "body must be JSON"})
            if isinstance(data, dict):
                email = str(data.get("email") or "")
                name = str(data.get("name") or "")
        else:
            form = parse_qs(raw.decode("utf-8", "replace"))
            email = form.get("email", [""])[0]
            name = form.get("name", [""])[0]
        email = email.strip()
        name = name.strip()[:80]

        def answer(status, obj, inner):
            if wants_json:
                return self.reply_json(status, obj)
            return self.reply(status, _page_html(
                "Nova Fox — free copies", inner), "text/html; charset=utf-8")

        back = '<p><a href="/api/v2/giveaway">Back to the giveaway</a></p>'
        if not _EMAIL_RE.match(email):
            return answer(400, {"ok": False, "error": "bad email"},
                          "<p>That email doesn't look right — check it "
                          "and try again.</p>" + back)
        mail = None
        with _giveaway_lock:
            state = giveaway_load()
            counts = giveaway_counts(state)
            if not giveaway_open(counts):
                return answer(200, {"ok": False, "status": "closed"},
                              "<p><strong>All %d giveaway copies are "
                              "given.</strong> The giveaway is closed — "
                              "thank you for coming by.</p>" % GIVEAWAY_CAP)
            low = email.lower()
            prior = [c for c in state.get("claims", [])
                     if str(c.get("email", "")).lower() == low]
            if any(c.get("status") == "approved" for c in prior):
                return answer(200, {"ok": True, "status": "already-yours"},
                              "<p>That email already has a giveaway copy "
                              "— its key was sent when Will approved "
                              "it. If it's not in your inbox, check Spam "
                              "or Junk — it may have landed there.</p>")
            if any(c.get("status") == "pending" for c in prior):
                return answer(200, {"ok": True, "status": "already-waiting"},
                              "<p>That email already has an ask waiting. "
                              "Will reads them in order — sit tight.</p>")
            if counts["pending"] >= GIVEAWAY_MAX_PENDING:
                return answer(503, {"ok": False, "status": "paused"},
                              "<p>Asks are paused just now — too many "
                              "are waiting. Please try again later.</p>")
            claim = {"id": "gw-" + secrets.token_hex(4), "email": email,
                     "name": name, "status": "pending",
                     "claimed_ee": current_ee(),
                     "claimed_at": int(time.time())}
            state["claims"].append(claim)
            giveaway_save(state)
            counts = giveaway_counts(state)
            mail = (GIVEAWAY_APPROVAL_EMAIL,) + _approval_mail(claim, counts)
            log("giveaway claim %s pending at EE %d (%d of %d given)"
                % (claim["id"], claim["claimed_ee"], counts["approved"],
                   GIVEAWAY_CAP))
        if GIVEAWAY_APPROVAL_EMAIL:
            send_mail(*mail)
        else:
            log("giveaway: NP_GIVEAWAY_APPROVAL_EMAIL unset; "
                "approval request spooled")
            _mail_to_file("approval-address-unset", mail[1], mail[2])
        return answer(200, {"ok": True, "status": "pending"},
                      "<p><strong>Got it — your ask is with Will.</strong> "
                      "If he says yes, your key will arrive at %s. "
                      "If it isn't in your inbox after a while, check "
                      "Spam or Junk — our mail is new and sometimes "
                      "lands there.</p>"
                      % html.escape(email))

    def giveaway_decide(self, q, action):
        # Opening the link IS the decision (design). The token binds
        # one claim + one action; the state machine settles it once.
        payload = giveaway_check_token(q.get("t", [""])[0])
        if payload is None or payload.get("act") != action:
            return self.reply(403, _page_html(
                "Nova Fox — giveaway",
                "<p>That link doesn't check out.</p>"),
                "text/html; charset=utf-8")
        mail = None
        status_code, inner = 200, ""
        with _giveaway_lock:
            state = giveaway_load()
            claim = next((c for c in state.get("claims", [])
                          if c.get("id") == payload["cid"]), None)
            if claim is None:
                status_code, inner = 404, \
                    "<p>That claim isn't in the book.</p>"
            elif claim.get("status") != "pending":
                inner = ("<p>This claim was already %s (EE %s). "
                         "Nothing changed.</p>"
                         % (claim["status"], claim.get("decided_ee", "—")))
            elif action == "deny":
                claim["status"] = "denied"
                claim["decided_ee"] = current_ee()
                giveaway_save(state)
                mail = (claim["email"],) + _deny_mail(claim)
                inner = ("<p>Denied. %s has been sent a kind note. "
                         "Nothing was issued.</p>"
                         % html.escape(claim["email"]))
                log("giveaway claim %s DENIED at EE %d"
                    % (claim["id"], claim["decided_ee"]))
            else:
                counts = giveaway_counts(state)
                if counts["approved"] >= GIVEAWAY_CAP:
                    inner = ("<p>The giveaway is full — %d of %d given. "
                             "This claim stays waiting, and no key was "
                             "sent.</p>" % (counts["approved"], GIVEAWAY_CAP))
                else:
                    st, body = sq_request(
                        "GET", "/api/v2/select?p=%s&c=%s" % (PHEXT, ECO_COORD))
                    if st != 200:
                        status_code, inner = 502, \
                            ("<p>The chart didn't answer, so nothing "
                             "was decided. Try the link again in a "
                             "moment.</p>")
                    else:
                        issued, _red = parse_eco_ledger(
                            body.decode("utf-8", "replace"))
                        key = mint_giveaway_key(issued)
                        line = "gift-issued|%s|%s\n" % (
                            gift_key_hash(key), GIVEAWAY_GIVER)
                        st2, _r = sq_request(
                            "POST", "/api/v2/insert?p=%s&c=%s"
                            % (PHEXT, ECO_COORD), line.encode("utf-8"))
                        if st2 != 200:
                            status_code, inner = 502, \
                                ("<p>The chart didn't answer, so "
                                 "nothing was decided. Try the link "
                                 "again in a moment.</p>")
                        else:
                            claim["status"] = "approved"
                            claim["decided_ee"] = current_ee()
                            claim["key"] = key
                            claim["key_hash"] = gift_key_hash(key)
                            giveaway_save(state)
                            mail = (claim["email"],) + _key_mail(claim, key)
                            counts = giveaway_counts(state)
                            inner = ("<p>Approved. The key is on its way "
                                     "to %s. %d of %d given.</p>"
                                     % (html.escape(claim["email"]),
                                        counts["approved"], GIVEAWAY_CAP))
                            log("giveaway claim %s APPROVED at EE %d "
                                "(%d of %d given)"
                                % (claim["id"], claim["decided_ee"],
                                   counts["approved"], GIVEAWAY_CAP))
        if mail:
            send_mail(*mail)
        return self.reply(status_code, _page_html(
            "Nova Fox — giveaway", inner), "text/html; charset=utf-8")

    # -- the hand-off
    def game_login(self, q):
        back = q.get("back", [GAME_ORIGIN + "/"])[0]
        if not back.startswith(GAME_ORIGIN) or any(ch in back for ch in ' \t\r\n"<>'):
            back = GAME_ORIGIN + "/"
        sess = session_lookup(self.headers.get("Cookie", ""))
        if sess is None:
            return self.reply(502, b"phext.tech sign-in is unreachable from here; try again in a moment.")
        if sess.get("signed_in"):
            sub = sess.get("who") or sess.get("handle") or ""
            name = sess.get("name") or sess.get("handle") or sub
            if sub:
                token = mint_token(sub, name)
                base = back.split("#")[0]
                return self.redirect(base + "#np_token=" + token)
        # Not signed in: hand the player to the platform's own
        # sign-in, carrying the way back here in ?next=.
        me = "/api/game-login?back=" + quote(back, safe="")
        return self.redirect(PUBLIC_BASE + "/?next=" + quote(me, safe=""))


def main():
    if not SQ_KEY:
        log("FATAL: SQ key file unreadable (NP_SQ_KEY_FILE)")
        sys.exit(1)
    if not TOKEN_SECRET:
        log("FATAL: token secret file unreadable (NP_SECRET_FILE)")
        sys.exit(1)
    server = ThreadingHTTPServer(("127.0.0.1", PORT), Handler)
    log("listening on 127.0.0.1:%d for phext %s (SQ at %s)" % (PORT, PHEXT, SQ_BASE))
    server.serve_forever()


if __name__ == "__main__":
    main()
