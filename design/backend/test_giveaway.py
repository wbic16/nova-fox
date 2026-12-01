#!/usr/bin/env python3
"""Unit tests for the gateway's giveaway channel (EE ~1404).

Run: python3 -m unittest test_giveaway -v   (from this directory)

SQ is faked at the module's own seam (sq_request) with an in-memory
scroll store; the HTTP legs run against the real Handler on an
ephemeral loopback port. Mail runs in file mode to a temp spool —
the test transport (live routing differs: see GIVEAWAY-DESIGN.md).
The cap is set to 2 so the identical mechanism exercises closure.

Covers F-GAME-49 at the gateway surface:
  claim stands pending + approval email carries both signed links
  approve mints the key on the gift lane (ledger gift-issued line),
    emails the key, and the key validates at the license door
  deny issues nothing and sends the kind note
  the cap counts approvals: at cap the channel closes to new
    claims and a further approval is refused (no 101st)
  duplicate emails: already-waiting / already-yours
  forged or cross-action decision tokens are refused
  the uptake funnel counts claims/decisions/redemption/first
    session; the first session stamps on first validated connect
"""

import http.client
import json
import os
import re
import tempfile
import threading
import unittest
from http.server import ThreadingHTTPServer
from urllib.parse import parse_qs, urlparse

_tmp = tempfile.mkdtemp(prefix="np-gw-giveaway-test-")
for env, val in (("NP_SQ_KEY_FILE", "test-sq-key"),
                 ("NP_SECRET_FILE", "test-token-secret")):
    p = os.path.join(_tmp, env.lower())
    with open(p, "w", encoding="utf-8") as f:
        f.write(val)
    os.environ[env] = p

import gateway  # noqa: E402

gateway.GIVEAWAY_FILE = os.path.join(_tmp, "claims.json")
gateway.GIVEAWAY_MAIL_DIR = os.path.join(_tmp, "mail")
gateway.GIVEAWAY_MAIL_MODE = "file"
gateway.GIVEAWAY_APPROVAL_EMAIL = "approver@test.invalid"
gateway.GIVEAWAY_CAP = 2

LED = gateway.ECO_COORD

# -- fake SQ at the module seam -------------------------------------------------
_store = {}


def fake_sq(method, path, body=None):
    q = parse_qs(urlparse(path).query)
    c = q.get("c", [""])[0]
    if path.startswith("/api/v2/select"):
        if c in _store:
            return 200, _store[c].encode("utf-8")
        return 404, b""
    if path.startswith("/api/v2/insert"):
        _store[c] = _store.get(c, "") + (body or b"").decode("utf-8")
        return 200, b"{}"
    if path.startswith("/api/v2/update"):
        _store[c] = (body or b"").decode("utf-8")
        return 200, b"{}"
    if path.startswith("/api/v2/version"):
        return 200, b'"0.6.0"'
    return 404, b""


gateway.sq_request = fake_sq


def mails():
    d = gateway.GIVEAWAY_MAIL_DIR
    if not os.path.isdir(d):
        return []
    out = []
    for fn in sorted(os.listdir(d)):
        with open(os.path.join(d, fn), encoding="utf-8") as f:
            out.append(f.read())
    return out


def load_claims():
    if not os.path.exists(gateway.GIVEAWAY_FILE):
        return []
    with open(gateway.GIVEAWAY_FILE, encoding="utf-8") as f:
        return json.load(f)["claims"]


class GiveawayTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.server = ThreadingHTTPServer(("127.0.0.1", 0), gateway.Handler)
        cls.port = cls.server.server_address[1]
        cls.thread = threading.Thread(target=cls.server.serve_forever,
                                      daemon=True)
        cls.thread.start()

    @classmethod
    def tearDownClass(cls):
        cls.server.shutdown()

    def setUp(self):
        _store.clear()
        _store[LED] = ""
        gateway._claim_rate.clear()
        gateway.mail_rate_reset()
        for p in (gateway.GIVEAWAY_FILE,):
            if os.path.exists(p):
                os.remove(p)
        d = gateway.GIVEAWAY_MAIL_DIR
        if os.path.isdir(d):
            for fn in os.listdir(d):
                os.remove(os.path.join(d, fn))

    # -- HTTP helpers
    def req(self, method, path, body=None, ctype=None):
        conn = http.client.HTTPConnection("127.0.0.1", self.port, timeout=5)
        headers = {}
        if ctype:
            headers["Content-Type"] = ctype
        conn.request(method, path, body=body, headers=headers)
        r = conn.getresponse()
        data = r.read().decode("utf-8")
        conn.close()
        return r.status, data

    def claim(self, email, name=""):
        body = "email=%s&name=%s" % (email.replace("@", "%40"), name)
        return self.req("POST", "/api/v2/giveaway", body,
                        "application/x-www-form-urlencoded")

    def approval_links(self):
        """(approve_path, deny_path) from the newest approval email."""
        for m in reversed(mails()):
            if "new claim to approve" in m:
                links = re.findall(r"(/api/v2/giveaway/(?:approve|deny)\?t=\S+)", m)
                assert len(links) == 2, m
                return links[0], links[1]
        raise AssertionError("no approval email found in %r" % (mails(),))

    # -- the legs
    def test_claim_pending_and_approval_email(self):
        status, page = self.claim("fox@example.com", "Foxy")
        self.assertEqual(status, 200)
        self.assertIn("your ask is with Will", page)
        claims = load_claims()
        self.assertEqual(len(claims), 1)
        self.assertEqual(claims[0]["status"], "pending")
        self.assertEqual(claims[0]["email"], "fox@example.com")
        ms = mails()
        self.assertEqual(len(ms), 1)
        self.assertIn("To: approver@test.invalid", ms[0])
        approve, deny = self.approval_links()
        self.assertIn("approve", approve)
        self.assertIn("deny", deny)
        # the claim writes nothing to any phext
        self.assertEqual(_store[LED], "")

    def test_approve_issues_key_that_validates(self):
        self.claim("fox@example.com", "Foxy")
        approve, _deny = self.approval_links()
        status, page = self.req("GET", approve)
        self.assertEqual(status, 200)
        self.assertIn("Approved", page)
        claims = load_claims()
        self.assertEqual(claims[0]["status"], "approved")
        key = claims[0]["key"]
        self.assertRegex(key, r"^NFG-([A-Z2-7]{4}-){3}[A-Z2-7]{4}$")
        # the ledger carries the hash only, giver = giveaway
        h = gateway.gift_key_hash(key)
        self.assertIn("gift-issued|%s|giveaway" % h, _store[LED])
        self.assertNotIn(key, _store[LED])
        # the claimant was emailed the key itself
        key_mails = [m for m in mails() if "Your Nova Fox key" in m]
        self.assertEqual(len(key_mails), 1)
        self.assertIn(key, key_mails[0])
        self.assertIn("To: fox@example.com", key_mails[0])
        # the key validates at the one license door, as a gift
        status, ans = self.req(
            "POST", "/api/v2/license-session",
            json.dumps({"key": key, "name": "Foxy"}), "application/json")
        self.assertEqual(status, 200)
        ans = json.loads(ans)
        self.assertTrue(ans["paid"])
        self.assertEqual(ans["source"], "gift")
        # ... and that connect stamped the first session
        claims = load_claims()
        self.assertTrue(claims[0].get("first_session_ee"))

    def test_deny_issues_nothing(self):
        self.claim("fox@example.com")
        _approve, deny = self.approval_links()
        status, page = self.req("GET", deny)
        self.assertEqual(status, 200)
        self.assertIn("Denied", page)
        self.assertEqual(load_claims()[0]["status"], "denied")
        self.assertEqual(_store[LED], "")  # nothing issued, anywhere
        notes = [m for m in mails() if "giveaway ask" in m]
        self.assertEqual(len(notes), 1)
        self.assertIn("To: fox@example.com", notes[0])

    def test_decision_is_single_and_links_are_bound(self):
        self.claim("fox@example.com")
        approve, deny = self.approval_links()
        self.req("GET", approve)
        # the deny link is dead after the approve settled the claim
        status, page = self.req("GET", deny)
        self.assertEqual(status, 200)
        self.assertIn("already approved", page)
        issued = [ln for ln in _store[LED].split("\n")
                  if ln.startswith("gift-issued|")]
        self.assertEqual(len(issued), 1)
        # a forged token is refused; a token used at the wrong
        # action is refused
        status, _ = self.req("GET", "/api/v2/giveaway/approve?t=gwg1.forged.x")
        self.assertEqual(status, 403)
        self.claim("two@example.com")
        approve2, _ = self.approval_links()
        wrong = approve2.replace("/approve?", "/deny?")
        status, _ = self.req("GET", wrong)
        self.assertEqual(status, 403)

    def test_duplicate_email_states(self):
        self.claim("fox@example.com")
        status, page = self.claim("fox@example.com")
        self.assertIn("already has an ask waiting", page)
        self.assertEqual(len(load_claims()), 1)
        approve, _ = self.approval_links()
        self.req("GET", approve)
        status, page = self.claim("fox@example.com")
        self.assertIn("already has a giveaway copy", page)
        self.assertEqual(len(load_claims()), 1)

    def test_cap_closes_channel_and_refuses_further_approval(self):
        self.claim("a@example.com")
        self.claim("b@example.com")
        self.claim("c@example.com")
        # approve a and b -> cap (2) reached
        for _ in range(2):
            approve, _ = self.approval_links_for_next()
            self.req("GET", approve)
        counts = gateway.giveaway_counts(gateway.giveaway_load())
        self.assertEqual(counts["approved"], 2)
        # new claims are refused: the channel has closed
        # (reset the mail rate limiter first: 4 claims from one IP in
        # one test would otherwise trip the 3/hour hold — that gate
        # has its own coverage; this test is about the cap)
        gateway.mail_rate_reset()
        status, page = self.claim("d@example.com")
        self.assertIn("All 2 giveaway copies are given", page)
        self.assertEqual(len(load_claims()), 3)
        # and the leftover pending claim cannot become a 3rd grant
        approve_c = None
        for m in mails():
            if "new claim to approve" in m and "c@example.com" in m:
                approve_c = re.findall(
                    r"(/api/v2/giveaway/approve\?t=\S+)", m)[0]
        self.assertIsNotNone(approve_c)
        status, page = self.req("GET", approve_c)
        self.assertIn("giveaway is full", page)
        self.assertEqual(load_claims()[2]["status"], "pending")
        issued = [ln for ln in _store[LED].split("\n")
                  if ln.startswith("gift-issued|")]
        self.assertEqual(len(issued), 2)
        # state + page agree the channel is closed
        status, state = self.req("GET", "/api/v2/giveaway/state")
        state = json.loads(state)
        self.assertFalse(state["open"])
        self.assertEqual(state["granted"], 2)
        self.assertEqual(state["remaining"], 0)

    def approval_links_for_next(self):
        """The approve/deny links of the oldest unapproved claim's
        approval email (approval emails arrive in claim order)."""
        decided = {c["email"] for c in load_claims()
                   if c["status"] != "pending"}
        for m in mails():
            if "new claim to approve" not in m:
                continue
            who = re.search(r"Who: .* <([^>]+)>", m)
            if who and who.group(1) not in decided:
                links = re.findall(
                    r"(/api/v2/giveaway/(?:approve|deny)\?t=\S+)", m)
                return links[0], links[1]
        raise AssertionError("no undecided approval email")

    def test_uptake_funnel(self):
        self.claim("a@example.com")
        self.claim("b@example.com")
        approve, _ = self.approval_links_for_next()
        self.req("GET", approve)
        claim_a = load_claims()[0]
        key = claim_a["key"]
        # a validated connect (first session) ...
        self.req("POST", "/api/v2/license-session",
                 json.dumps({"key": key, "name": "A"}), "application/json")
        # ... and an in-game redemption recorded in the ledger
        _store[LED] += "gift-redeemed|%s|A\n" % claim_a["key_hash"]
        status, up = self.req("GET", "/api/v2/giveaway/uptake")
        up = json.loads(up)
        self.assertEqual(up["claims"], 2)
        self.assertEqual(up["pending"], 1)
        self.assertEqual(up["approved"], 1)
        self.assertEqual(up["keys_issued"], 1)
        self.assertEqual(up["redeemed"], 1)
        self.assertEqual(up["first_sessions"], 1)
        self.assertTrue(up["open"])
        # counts only: no personal data in the funnel read
        self.assertNotIn("example.com", json.dumps(up))

    def test_page_open_copy(self):
        status, page = self.req("GET", "/api/v2/giveaway")
        self.assertEqual(status, 200)
        self.assertIn("Ask for a copy", page)
        self.assertIn("2 of 2 are still to give", page)


if __name__ == "__main__":
    unittest.main()
