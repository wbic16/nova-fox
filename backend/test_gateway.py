#!/usr/bin/env python3
"""Unit tests for the nova-phox gateway's license validation (W-3).

Run: python3 -m unittest test_gateway -v   (from this directory)

The SQ host and Gumroad's door are faked at the module's own seams
(sq_request / urllib.request.urlopen); the HTTP legs run against the
real Handler on an ephemeral loopback port. The FNV-1a-64 parity
vector was produced by the game's own economy.js (giftKeyHash) —
see W3-PRODUCER-REPORT.md.
"""

import hashlib
import http.client
import json
import os
import tempfile
import threading
import unittest
import urllib.error
import urllib.request
from http.server import ThreadingHTTPServer

# Secrets must exist before the module reads its env at import.
_tmp = tempfile.mkdtemp(prefix="np-gw-test-")
for env, val in (("NP_SQ_KEY_FILE", "test-sq-key"),
                 ("NP_SECRET_FILE", "test-token-secret")):
    p = os.path.join(_tmp, env.lower())
    with open(p, "w", encoding="utf-8") as f:
        f.write(val)
    os.environ[env] = p

import gateway  # noqa: E402

TEST_GIFT = "NFG-AAAA-BBBB-CCCC-DDDD"
TEST_GIFT_HASH = gateway.gift_key_hash(TEST_GIFT)
LEDGER_ISSUED = "gift-issued|%s|TESTGIVER-W3|1700000000000\n" % TEST_GIFT_HASH
LEDGER_REDEEMED_BY_OTHER = LEDGER_ISSUED + \
    "gift-redeemed|%s|TESTBUYER-W3|1700000001000\n" % TEST_GIFT_HASH


class FakeSQ:
    def __init__(self, ledger=""):
        self.ledger = ledger

    def __call__(self, method, path, body=None):
        if path.startswith("/api/v2/select"):
            return 200, self.ledger.encode("utf-8")
        if path == "/api/v2/version":
            return 200, b"0.6.0"
        return 404, b""


class FakeGumroad:
    """Answers like Gumroad's door: HTTP 404 + JSON for a bad key."""

    def __init__(self, mode):
        self.mode = mode
        self.calls = 0

    def __call__(self, req, timeout=None):
        self.calls += 1
        if self.mode == "bad":
            body = json.dumps({
                "success": False,
                "message": "That license does not exist for the provided product.",
            }).encode("utf-8")
            raise urllib.error.HTTPError(
                req.full_url, 404, "not found", {}, _Body(body))
        if self.mode == "refunded":
            payload = {"success": True, "purchase": {"refunded": True}}
        else:
            payload = {"success": True,
                       "purchase": {"sale_id": "TEST-SALE-1", "refunded": False}}
        return _Resp(json.dumps(payload).encode("utf-8"))


class _Body:
    def __init__(self, data):
        self._data = data

    def read(self):
        return self._data

    def close(self):
        pass


class _Resp:
    def __init__(self, data):
        self._data = data

    def __enter__(self):
        return self

    def __exit__(self, *a):
        return False

    def read(self):
        return self._data


class LicenseLogicTests(unittest.TestCase):
    def setUp(self):
        gateway._license_cache.clear()
        self.sq = FakeSQ()
        gateway.sq_request_orig = gateway.sq_request
        gateway.sq_request = self.sq
        self._urlopen = urllib.request.urlopen

    def tearDown(self):
        gateway.sq_request = gateway.sq_request_orig
        urllib.request.urlopen = self._urlopen

    def gumroad(self, mode):
        fake = FakeGumroad(mode)
        urllib.request.urlopen = fake
        return fake

    def test_fnv_parity_vector(self):
        # economy.js giftKeyHash("NFG-TEST-TEST-TEST-TEST"), computed
        # by the game's own module on the hub (W-3 recon).
        self.assertEqual(gateway.gift_key_hash("NFG-TEST-TEST-TEST-TEST"),
                         FNV_PARITY_VECTOR)

    def test_no_key_is_a_free_session(self):
        a = gateway.validate_license("", "TESTFOX-W3")
        self.assertFalse(a["paid"])
        self.assertEqual(a["reason"], "none")

    def test_gift_issued_unredeemed_validates(self):
        self.sq.ledger = LEDGER_ISSUED
        a = gateway.validate_license(TEST_GIFT, "TESTBUYER-W3")
        self.assertTrue(a["paid"])
        self.assertEqual(a["source"], "gift")

    def test_gift_never_issued_refused_by_name(self):
        self.sq.ledger = ""
        a = gateway.validate_license(TEST_GIFT, "TESTBUYER-W3")
        self.assertFalse(a["paid"])
        self.assertEqual(a["reason"], "unknown")
        self.assertIn("no record of that gift key", a["message"])

    def test_gift_spent_refuses_the_second_fox(self):
        self.sq.ledger = LEDGER_REDEEMED_BY_OTHER
        a = gateway.validate_license(TEST_GIFT, "TESTBUYER2-W3")
        self.assertFalse(a["paid"])
        self.assertEqual(a["reason"], "spent")
        self.assertIn("already been spent", a["message"])

    def test_gift_redeemed_by_the_same_fox_still_validates(self):
        self.sq.ledger = LEDGER_REDEEMED_BY_OTHER
        a = gateway.validate_license(TEST_GIFT, "TESTBUYER-W3")
        self.assertTrue(a["paid"])

    def test_gumroad_fake_key_rejected_with_the_doors_own_words(self):
        self.gumroad("bad")
        a = gateway.validate_license("FAKE-KEY-W3", "TESTFOX-W3")
        self.assertFalse(a["paid"])
        self.assertEqual(a["reason"], "rejected")
        self.assertIn("does not exist", a["message"])

    def test_gumroad_valid_key_validates_and_caches(self):
        fake = self.gumroad("good")
        a = gateway.validate_license("REALSHAPED-KEY-W3", "TESTFOX-W3")
        self.assertTrue(a["paid"])
        self.assertEqual(a["source"], "gumroad")
        b = gateway.validate_license("REALSHAPED-KEY-W3", "TESTFOX-W3")
        self.assertTrue(b["paid"])
        self.assertEqual(fake.calls, 1)  # the second answer was cached

    def test_gumroad_refunded_key_refused(self):
        self.gumroad("refunded")
        a = gateway.validate_license("REFUNDED-KEY-W3", "TESTFOX-W3")
        self.assertFalse(a["paid"])
        self.assertEqual(a["reason"], "refunded")


class LicenseHttpTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        gateway.sq_request_orig = gateway.sq_request
        gateway.sq_request = FakeSQ(LEDGER_ISSUED)
        cls.server = ThreadingHTTPServer(("127.0.0.1", 0), gateway.Handler)
        cls.port = cls.server.server_address[1]
        cls.thread = threading.Thread(target=cls.server.serve_forever, daemon=True)
        cls.thread.start()

    @classmethod
    def tearDownClass(cls):
        cls.server.shutdown()
        gateway.sq_request = gateway.sq_request_orig

    def post(self, path, obj, token=None):
        conn = http.client.HTTPConnection("127.0.0.1", self.port, timeout=5)
        headers = {"Content-Type": "application/json"}
        if token:
            headers["Authorization"] = "Bearer " + token
        conn.request("POST", path, json.dumps(obj), headers)
        r = conn.getresponse()
        body = r.read()
        conn.close()
        return r.status, json.loads(body.decode("utf-8"))

    def test_endpoint_gift_validates(self):
        status, a = self.post("/api/v2/license-session",
                              {"key": TEST_GIFT, "name": "TESTBUYER-W3"})
        self.assertEqual(status, 200)
        self.assertTrue(a["ok"])
        self.assertTrue(a["paid"])
        self.assertEqual(a["source"], "gift")

    def test_endpoint_no_key_free(self):
        status, a = self.post("/api/v2/license-session", {"name": "TESTFOX-W3"})
        self.assertEqual(status, 200)
        self.assertFalse(a["paid"])
        self.assertEqual(a["reason"], "none")

    def test_endpoint_malformed_body_400(self):
        conn = http.client.HTTPConnection("127.0.0.1", self.port, timeout=5)
        conn.request("POST", "/api/v2/license-session", "{not json",
                     {"Content-Type": "application/json"})
        r = conn.getresponse()
        r.read()
        conn.close()
        self.assertEqual(r.status, 400)

    def test_endpoint_body_name_wins_for_gift_ownership(self):
        # The ledger's gift lines carry FOX names (what the game
        # writes with), so the presenting fox's name judges ownership;
        # the token's account name is a different namespace and only
        # fills in when the body names nobody.
        gateway.sq_request = FakeSQ(LEDGER_REDEEMED_BY_OTHER)
        try:
            token = gateway.mint_token("test-sub-w3", "ACCOUNT-NAME-W3")
            status, a = self.post("/api/v2/license-session",
                                  {"key": TEST_GIFT, "name": "TESTBUYER-W3"},
                                  token=token)
            self.assertEqual(status, 200)
            self.assertTrue(a["paid"])  # the fox who redeemed it
            status, a = self.post("/api/v2/license-session",
                                  {"key": TEST_GIFT}, token=token)
            self.assertEqual(status, 200)
            self.assertFalse(a["paid"])  # token name alone does not own it
            self.assertEqual(a["reason"], "spent")
        finally:
            gateway.sq_request = FakeSQ(LEDGER_ISSUED)

    def test_insert_still_requires_login(self):
        conn = http.client.HTTPConnection("127.0.0.1", self.port, timeout=5)
        conn.request("POST", "/api/v2/insert?p=nova-phox-world&c=1.1.1/1.1.1/1.1.1",
                     "x\n", {"Content-Type": "text/plain"})
        r = conn.getresponse()
        r.read()
        conn.close()
        self.assertEqual(r.status, 401)


FNV_PARITY_VECTOR = "b57a9306865978c2"

if __name__ == "__main__":
    unittest.main()
