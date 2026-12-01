#!/usr/bin/env python3
"""Unit tests for the gateway's X-factor grant check-and-set (EE 1339).

Run: python3 -m unittest test_xfactor -v   (from this directory)

SQ is faked at the module's own seam (sq_request) with an in-memory
scroll store; the HTTP legs run against the real Handler on an
ephemeral loopback port — the same pattern as test_collect.py.
Covers X-FACTOR-DESIGN.md fixtures F-GAME-17..23 at the gateway
surface (the played-path / game-surface halves of those fixtures
belong to later consumer legs and are NOT claimed here):
  17 grant exactly once (+ welcome beat on the granting login only)
  18 non-mutual gets none, writes nothing
  19 already-bought mutual: no grant record, OG markers still apply
  20 grant != sale in the read-back (sales unchanged, granted +1)
  21 handle change survives: accountId match, registry learns handle
  22 OG tier on login (og true, halo true, credit_multiplier 2)
  23 non-OG mutual (multiplier 1, halo false)
Plus: handle-fallback match teaches the row its accountId; the 419
unknown-era policy (grant fires, og stays unknown-era, multiplier 1);
Will's rows are not grantable; no token is a 401; the welcome text
is marked DRAFT (D-8).
F-GAME-48 (EE ~1402 anytime claim): a read ("claim": false) reports
claimable and writes nothing; the claim lands in a later session,
exactly once, beat at claim; a repeat claim returns the existing
grant; a non-entitled account cannot claim in either mode.
"""

import http.client
import json
import os
import tempfile
import threading
import unittest
from http.server import ThreadingHTTPServer
from urllib.parse import parse_qs, urlparse

_tmp = tempfile.mkdtemp(prefix="np-gw-xfactor-test-")
for env, val in (("NP_SQ_KEY_FILE", "test-sq-key"),
                 ("NP_SECRET_FILE", "test-token-secret")):
    p = os.path.join(_tmp, env.lower())
    with open(p, "w", encoding="utf-8") as f:
        f.write(val)
    os.environ[env] = p

import gateway  # noqa: E402

REG = gateway.MUTUAL_REGISTRY_COORD
PUR = gateway.PURCHASE_COORD
LED = gateway.LEDGER_COORD

REGISTRY = (
    "mutual-registry|6|ee1339\n"
    "policy|activation_set: all-placed\n"
    "fields|account_id|handle|display_name|kind|strict_mutual|appear|first_contact|og|og_basis|placed|grantable\n"
    # a placed non-OG mutual
    "person|1001|mutualone|-|detected|true|2023-05|2023-05-01|false|strict-mutual+first_contact>=2025-01-01|true|true\n"
    # a placed OG mutual
    "person|1002|ogperson|-|detected|true|2015-03|2015-03-01|true|strict-mutual+first_contact<2025-01-01|true|true\n"
    # a placed person, not a strict mutual (activation set: all placed)
    "person|1003|placedfan|-|detected|false|2024-01|-|false|not-strict-mutual|true|true\n"
    # Will's own row: never grantable
    "person|1004|wbic32|Will Bickford|wbic32|true|2009-06|2009-06-17|true|strict-mutual+first_contact<2025-01-01|true|false\n"
    # an unknown-era mutual (one of the 419): id only, tier unresolved
    "person|1005|-|-|registry-only|true|-|-|unknown-era|unknown-era|false|true\n"
    # a handle-only row: accountId not yet learned
    "person|-|handleonly|-|detected|false|2022-02|-|false|not-strict-mutual|true|true\n"
)


class FakeSQStore:
    """In-memory SQ: select reads, insert appends, update replaces."""

    def __init__(self, purchase=""):
        self.scrolls = {REG: REGISTRY, PUR: purchase, LED: ""}
        self.inserts = []  # (coord, text)
        self.updates = []  # (coord, text)

    def __call__(self, method, path, body=None):
        q = parse_qs(urlparse(path).query)
        c = q.get("c", [""])[0]
        if method == "GET" and path.startswith("/api/v2/select"):
            return 200, self.scrolls.get(c, "").encode("utf-8")
        if method == "POST" and path.startswith("/api/v2/insert"):
            text = body.decode("utf-8")
            self.inserts.append((c, text))
            self.scrolls[c] = self.scrolls.get(c, "") + text
            return 200, b""
        if method == "POST" and path.startswith("/api/v2/update"):
            text = body.decode("utf-8")
            self.updates.append((c, text))
            self.scrolls[c] = text
            return 200, b""
        if path == "/api/v2/version":
            return 200, b"0.6.0"
        return 404, b""


class XFactorHttpTests(unittest.TestCase):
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
        self.sq = FakeSQStore()
        self._orig = gateway.sq_request
        gateway.sq_request = self.sq
        gateway._mutual_cache["by_id"] = None
        gateway._mutual_cache["expires"] = 0.0
        gateway._insert_log.clear()

    def tearDown(self):
        gateway.sq_request = self._orig

    def post(self, obj, token=None):
        conn = http.client.HTTPConnection("127.0.0.1", self.port,
                                          timeout=5)
        headers = {"Content-Type": "application/json"}
        if token:
            headers["Authorization"] = "Bearer " + token
        conn.request("POST", "/api/v2/xfactor", json.dumps(obj), headers)
        r = conn.getresponse()
        body = r.read()
        conn.close()
        return r.status, json.loads(body.decode("utf-8"))

    def token(self, sub="player-1"):
        return gateway.mint_token(sub, sub)

    # F-GAME-17 + 20 + 23: grant exactly once; read-back separation;
    # non-OG tier markers; welcome beat only on the granting login.
    def test_grant_exactly_once_and_readback(self):
        tok = self.token()
        status, a = self.post({"account_id": "1001",
                               "handle": "mutualone"}, token=tok)
        self.assertEqual(status, 200)
        self.assertEqual(a["status"], "granted")
        self.assertEqual(a["sales_count"], 0)
        self.assertEqual(a["sales_revenue"], 0)
        self.assertEqual(a["granted_count"], 1)  # F-GAME-20: +1
        self.assertFalse(a["og"])
        self.assertFalse(a["halo"])              # F-GAME-23
        self.assertEqual(a["credit_multiplier"], 1)
        self.assertTrue(a["welcome"]["beat"])    # beat on granting login
        self.assertEqual(a["welcome"]["text_status"], "DRAFT")  # D-8
        self.assertEqual(a["welcome"]["copy_line"],
                         "Yours — a gift of the wavefront.")
        grant_lines = [ln for ln in self.sq.scrolls[PUR].split("\n")
                       if ln.startswith("x-factor-grant|")]
        self.assertEqual(len(grant_lines), 1)
        self.assertIn("og:false", grant_lines[0])
        self.assertIn("revenue:0", grant_lines[0])
        self.assertIn("via:sso-x-login", grant_lines[0])
        self.assertIn("x-factor-grant|1001|", self.sq.scrolls[LED])
        # Second login: already-granted, NO write anywhere, no beat.
        writes = (len(self.sq.inserts), len(self.sq.updates))
        status, b = self.post({"account_id": "1001",
                               "handle": "mutualone"}, token=tok)
        self.assertEqual(b["status"], "already-granted")
        self.assertEqual(b["granted_count"], 1)
        self.assertEqual(b["sales_count"], 0)    # F-GAME-20 holds
        self.assertFalse(b["welcome"]["beat"])
        self.assertEqual(b["welcome"]["state"], "standing")
        self.assertEqual((len(self.sq.inserts), len(self.sq.updates)),
                         writes)

    # F-GAME-22: OG tier on login.
    def test_og_tier(self):
        status, a = self.post({"account_id": "1002",
                               "handle": "ogperson"}, token=self.token())
        self.assertEqual(a["status"], "granted")
        self.assertTrue(a["og"])
        self.assertTrue(a["halo"])
        self.assertEqual(a["credit_multiplier"], 2)
        self.assertIn("The halo is lit", a["welcome"]["beat_text"])
        self.assertIn("og:true", self.sq.scrolls[PUR])

    # F-GAME-18: non-mutual gets none; nothing written.
    def test_non_mutual_gets_none(self):
        status, a = self.post({"account_id": "424242",
                               "handle": "stranger"}, token=self.token())
        self.assertEqual(status, 200)
        self.assertEqual(a["status"], "no-match")
        self.assertIsNone(a["welcome"])
        self.assertEqual(self.sq.inserts, [])
        self.assertEqual(self.sq.updates, [])
        self.assertEqual(self.sq.scrolls[PUR], "")

    # F-GAME-19: already-bought mutual — no grant, OG markers apply.
    def test_already_bought_mutual(self):
        self.sq.scrolls[PUR] = \
            "gumroad-sale|1002|ogperson|revenue:10|ee:1200\n"
        status, a = self.post({"account_id": "1002",
                               "handle": "ogperson"}, token=self.token())
        self.assertEqual(a["status"], "already-bought")
        self.assertTrue(a["halo"])
        self.assertEqual(a["credit_multiplier"], 2)
        self.assertEqual(a["sales_count"], 1)
        self.assertEqual(a["sales_revenue"], 10)
        self.assertEqual(a["granted_count"], 0)
        self.assertEqual(self.sq.inserts, [])  # no grant, no mirror

    # F-GAME-21: handle change survives — accountId match, registry
    # row's handle updated, learned line carries the EE.
    def test_handle_change_survives(self):
        status, a = self.post({"account_id": "1001",
                               "handle": "NewHandle"}, token=self.token())
        self.assertEqual(a["status"], "granted")
        reg = self.sq.scrolls[REG]
        self.assertIn("person|1001|newhandle|", reg)
        learned = [ln for ln in reg.split("\n")
                   if ln.startswith("learned|1001|handle:newhandle|")]
        self.assertEqual(len(learned), 1)
        self.assertIn("was:mutualone", learned[0])
        self.assertIn("ee:%d" % gateway.current_ee(), learned[0])

    # Handle fallback teaches the row its accountId (design 2.3c).
    def test_handle_match_teaches_account_id(self):
        status, a = self.post({"account_id": "777",
                               "handle": "handleonly"},
                              token=self.token())
        self.assertEqual(a["status"], "granted")
        self.assertEqual(a["account_id"], "777")
        self.assertIn("person|777|handleonly|", self.sq.scrolls[REG])
        self.assertIn("learned|handleonly|account_id:777|",
                      self.sq.scrolls[REG])

    # D-3 policy: unknown-era rows grant; tier stays unresolved.
    def test_unknown_era_grants_tier_unresolved(self):
        status, a = self.post({"account_id": "1005",
                               "handle": "whoever"}, token=self.token())
        self.assertEqual(a["status"], "granted")
        self.assertEqual(a["og"], "unknown-era")
        self.assertFalse(a["halo"])
        self.assertEqual(a["credit_multiplier"], 1)
        self.assertIn("og:unknown-era", self.sq.scrolls[PUR])

    # Will's rows never grant.
    def test_will_row_not_grantable(self):
        status, a = self.post({"account_id": "1004",
                               "handle": "wbic32"}, token=self.token())
        self.assertEqual(a["status"], "not-grantable")
        self.assertEqual(self.sq.inserts, [])

    # F-GAME-48: the anytime claim (Will, EE ~1402). An OG whose
    # first login passed without claiming reads claimable (no
    # writes), claims in a later session (fresh token) exactly
    # once with the beat at claim, and cannot re-claim.
    def test_anytime_claim_og(self):
        ident = {"account_id": "1002", "handle": "ogperson"}
        # The read: claimable, tier read-back live, NO beat, and
        # nothing written anywhere.
        status, a = self.post({**ident, "claim": False},
                              token=self.token())
        self.assertEqual(status, 200)
        self.assertEqual(a["status"], "claimable")
        self.assertTrue(a["og"])
        self.assertTrue(a["halo"])
        self.assertEqual(a["credit_multiplier"], 2)
        self.assertEqual(a["welcome"]["state"], "claimable")
        self.assertFalse(a["welcome"]["beat"])
        self.assertEqual(self.sq.inserts, [])
        self.assertEqual(self.sq.updates, [])
        self.assertEqual(self.sq.scrolls[PUR], "")
        # The claim, in a later session (a fresh token): granted,
        # exactly one grant line, beat fires NOW.
        status, b = self.post({**ident, "claim": True},
                              token=self.token(sub="player-2"))
        self.assertEqual(b["status"], "granted")
        self.assertTrue(b["welcome"]["beat"])
        grant_lines = [ln for ln in self.sq.scrolls[PUR].split("\n")
                       if ln.startswith("x-factor-grant|")]
        self.assertEqual(len(grant_lines), 1)
        # Re-claim: a no-op returning the existing grant; no beat,
        # no second line, no writes at all.
        writes = (len(self.sq.inserts), len(self.sq.updates))
        status, c = self.post({**ident, "claim": True},
                              token=self.token(sub="player-3"))
        self.assertEqual(c["status"], "already-granted")
        self.assertEqual(c["grant"], grant_lines[0])
        self.assertFalse(c["welcome"]["beat"])
        self.assertEqual((len(self.sq.inserts), len(self.sq.updates)),
                         writes)
        # A read after the claim reports the standing state.
        status, d = self.post({**ident, "claim": False},
                              token=self.token())
        self.assertEqual(d["status"], "already-granted")
        self.assertEqual(d["grant"], grant_lines[0])
        self.assertEqual(d["welcome"]["state"], "standing")

    # F-GAME-48, negative leg: a non-entitled account cannot claim
    # in either mode, and Will's not-grantable row cannot either.
    def test_anytime_claim_non_entitled_cannot(self):
        for mode in (False, True):
            status, a = self.post({"account_id": "424242",
                                   "handle": "stranger",
                                   "claim": mode}, token=self.token())
            self.assertEqual(a["status"], "no-match")
            status, b = self.post({"account_id": "1004",
                                   "handle": "wbic32",
                                   "claim": mode}, token=self.token())
            self.assertEqual(b["status"], "not-grantable")
        self.assertEqual(self.sq.inserts, [])
        self.assertEqual(self.sq.updates, [])

    # F-GAME-48 scope pin: nobody's entitlement changed — a non-OG
    # mutual's grant is claimable anytime too (multiplier 1), and
    # a read never teaches the registry (no learned| line, scroll
    # byte-identical) even when the handle has changed.
    def test_anytime_claim_mutual_and_read_purity(self):
        reg_before = self.sq.scrolls[REG]
        status, a = self.post({"account_id": "1001",
                               "handle": "NewName", "claim": False},
                              token=self.token())
        self.assertEqual(a["status"], "claimable")
        self.assertFalse(a["og"])
        self.assertEqual(a["credit_multiplier"], 1)
        self.assertEqual(self.sq.scrolls[REG], reg_before)
        status, b = self.post({"account_id": "1001",
                               "handle": "NewName", "claim": True},
                              token=self.token(sub="player-2"))
        self.assertEqual(b["status"], "granted")
        self.assertIn("og:false", self.sq.scrolls[PUR])
        # The claim (not the read) performs the self-healing join.
        self.assertIn("person|1001|newname|", self.sq.scrolls[REG])

    def test_no_token_is_401(self):
        status, a = self.post({"account_id": "1001",
                               "handle": "mutualone"})
        self.assertEqual(status, 401)
        self.assertEqual(self.sq.inserts, [])

    def test_no_x_identity_is_400(self):
        status, a = self.post({}, token=self.token())
        self.assertEqual(status, 400)
        self.assertEqual(self.sq.inserts, [])


if __name__ == "__main__":
    unittest.main()
