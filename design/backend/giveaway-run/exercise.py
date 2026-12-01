#!/usr/bin/env python3
"""Live synthetic exercise for the giveaway channel (scratch instance).

Runs against a scratch gateway on 127.0.0.1:18943 whose mail mode is
file (test sink), approval address is a test.invalid sink, cap is 2,
and whose claim state is a temp file. The only live surface it
touches is the economy ledger (gift-issued lines on approval) —
snapshotted first and restored byte-for-byte behind a guard that
aborts if any line it did not write appears.
"""
import hashlib
import json
import os
import re
import sys
import urllib.error
import urllib.request

BASE = "http://127.0.0.1:18943"
SQ = "http://127.0.0.1:18941"
LEDGER = "1.1.1/1.1.4/1.1.1"
MAIL = "/tmp/gw-test/mail"
STATE = "/tmp/gw-test/claims.json"
KEY = open(os.path.expanduser("~/nova-phox/sq-key.txt")).read().strip()
fails = []


def check(name, cond, detail=""):
    print("%s|%s|%s" % ("PASS" if cond else "FAIL", name, detail))
    if not cond:
        fails.append(name)


def http(method, url, data=None, ctype=None):
    req = urllib.request.Request(url, method=method, data=data)
    if ctype:
        req.add_header("Content-Type", ctype)
    try:
        with urllib.request.urlopen(req, timeout=10) as r:
            return r.status, r.read().decode("utf-8")
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode("utf-8")


def sq(method, op, coord, body=None):
    req = urllib.request.Request(
        "%s/api/v2/%s?p=nova-phox-world&c=%s" % (SQ, op, coord),
        method=method, data=body.encode("utf-8") if body is not None else None)
    req.add_header("Authorization", "Bearer " + KEY)
    try:
        with urllib.request.urlopen(req, timeout=10) as r:
            return r.status, r.read().decode("utf-8")
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode("utf-8")


def fnv(s):
    h = 0xcbf29ce484222325
    for ch in s:
        h ^= ord(ch)
        h = (h * 0x100000001b3) & 0xFFFFFFFFFFFFFFFF
    return format(h, "016x")


def mails():
    out = []
    for fn in sorted(os.listdir(MAIL)):
        with open(os.path.join(MAIL, fn), encoding="utf-8") as f:
            out.append(f.read())
    return out


def links_for(email):
    for m in mails():
        if "new claim to approve" in m and ("<%s>" % email) in m:
            found = re.findall(r"(http://127\.0\.0\.1:18943/api/v2/giveaway/(?:approve|deny)\?t=\S+)", m)
            if len(found) == 2:
                return found[0], found[1]
    return None, None


def claim(email, name=""):
    body = ("email=%s&name=%s" % (email.replace("@", "%40"), name)).encode()
    return http("POST", BASE + "/api/v2/giveaway", body,
                "application/x-www-form-urlencoded")


def claims_state():
    with open(STATE, encoding="utf-8") as f:
        return json.load(f)["claims"]


# -- pre-image of the ledger
st, ledger0 = sq("GET", "select", LEDGER)
sha0 = hashlib.sha256(ledger0.encode()).hexdigest()
check("ledger pre-image is the EE 1401 state", sha0.startswith("b98fa544"),
      sha0[:12])

# -- claims: A, B, C, E all go pending first
for who in ("a@gwtest.invalid", "b@gwtest.invalid",
            "c@gwtest.invalid", "e@gwtest.invalid"):
    st, page = claim(who, "Tester")
    check("claim %s pending" % who, st == 200 and "ask is with Will" in page)
check("4 claims recorded", len(claims_state()) == 4)
appr_a, _ = links_for("a@gwtest.invalid")
check("approval email carries scratch links", appr_a is not None)

# -- approve A: key minted on the gift lane, emailed, validates
st, page = http("GET", appr_a)
check("approve A page", st == 200 and "Approved" in page, page[:60])
key_a = None
for m in mails():
    if "Your Nova Fox key" in m and "To: a@gwtest.invalid" in m:
        km = re.search(r"(NFG-(?:[A-Z2-7]{4}-){3}[A-Z2-7]{4})", m)
        if km:
            key_a = km.group(1)
check("key emailed to A", key_a is not None)
hash_a = fnv(key_a.upper())
st, ledger_now = sq("GET", "select", LEDGER)
check("ledger carries gift-issued hash, giver=giveaway",
      ("gift-issued|%s|giveaway" % hash_a) in ledger_now)
check("ledger does NOT carry the key itself", key_a not in ledger_now)
st, ans = http("POST", BASE + "/api/v2/license-session",
               json.dumps({"key": key_a, "name": "Tester"}).encode(),
               "application/json")
ans = json.loads(ans)
check("key validates at the license door", ans.get("paid") is True
      and ans.get("source") == "gift", str(ans)[:80])

# -- deny B: nothing issued, kind note sent
_, deny_b = links_for("b@gwtest.invalid")
st, page = http("GET", deny_b)
check("deny B page", st == 200 and "Denied" in page)
check("deny note emailed", any("giveaway ask" in m and
      "To: b@gwtest.invalid" in m for m in mails()))

# -- approve C: cap (2) reached
appr_c, _ = links_for("c@gwtest.invalid")
st, page = http("GET", appr_c)
check("approve C page (cap reached)", st == 200 and "2 of 2 given" in page)

# -- approve E: refused, E stays pending, no third issuance
appr_e, _ = links_for("e@gwtest.invalid")
st, page = http("GET", appr_e)
check("approve E refused at cap", "giveaway is full" in page)
by_email = {c["email"]: c for c in claims_state()}
check("E stays pending", by_email["e@gwtest.invalid"]["status"] == "pending")

# -- claim D: the channel has closed
st, page = claim("d@gwtest.invalid")
check("claim D refused (closed)", "All 2 giveaway copies are given" in page)
check("D was not recorded", len(claims_state()) == 4)

# -- uptake funnel, incl. the redemption correlation read
st, up = http("GET", BASE + "/api/v2/giveaway/uptake")
up = json.loads(up)
check("uptake funnel", (up["claims"], up["pending"], up["approved"],
      up["denied"], up["keys_issued"], up["first_sessions"], up["open"])
      == (4, 1, 2, 1, 2, 1, False), str(up))
sq("POST", "insert", LEDGER, "gift-redeemed|%s|Tester\n" % hash_a)
st, up = http("GET", BASE + "/api/v2/giveaway/uptake")
check("uptake redeemed after ledger redemption line",
      json.loads(up)["redeemed"] == 1)

# -- cleanup: restore the ledger byte-for-byte behind a guard
st, ledger_now = sq("GET", "select", LEDGER)
mine = {"gift-issued|%s|giveaway" % hash_a,
        "gift-redeemed|%s|Tester" % hash_a}
key_c = by_email["c@gwtest.invalid"]["key"]
mine.add("gift-issued|%s|giveaway" % fnv(key_c.upper()))
extra = [ln for ln in ledger_now.split("\n")
         if ln and ln not in ledger0.split("\n")]
foreign = [ln for ln in extra if ln not in mine]
check("no foreign lines in the ledger", not foreign, str(foreign)[:120])
if not foreign:
    sq("POST", "update", LEDGER, ledger0)
    st, restored = sq("GET", "select", LEDGER)
    sha_r = hashlib.sha256(restored.encode()).hexdigest()
    check("ledger restored byte-for-byte", sha_r == sha0, sha_r[:12])
else:
    print("CLEANUP ABORTED — foreign lines present; ledger NOT restored")

print("verdict|%s" % ("PASS" if not fails else "FAIL: %s" % ",".join(fails)))
sys.exit(1 if fails else 0)
