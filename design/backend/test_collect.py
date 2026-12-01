#!/usr/bin/env python3
"""Unit tests for the gateway's collectibles check-and-set (EE 1325).

Run: python3 -m unittest test_collect -v   (from this directory)

SQ is faked at the module's own seam (sq_request) with an in-memory
scroll store; the HTTP legs run against the real Handler on an
ephemeral loopback port — the same pattern as test_gateway.py.
Covers COLLECTIBLES-DESIGN.md fixtures F-GAME-12/13/16 at the
gateway surface: first collect writes + returns the grant, a repeat
returns already-home with the original EE and writes nothing, an
unknown id is refused, no token is a 401, and two identities
collect independently into distinct scrolls.
"""

import http.client
import json
import os
import tempfile
import threading
import unittest
from http.server import ThreadingHTTPServer
from urllib.parse import parse_qs, urlparse

# Secrets must exist before the module reads its env at import.
_tmp = tempfile.mkdtemp(prefix="np-gw-collect-test-")
for env, val in (("NP_SQ_KEY_FILE", "test-sq-key"),
                 ("NP_SECRET_FILE", "test-token-secret")):
    p = os.path.join(_tmp, env.lower())
    with open(p, "w", encoding="utf-8") as f:
        f.write(val)
    os.environ[env] = p

import gateway  # noqa: E402

REGISTRY = (
    "entry|1|theia|1.1.1/1.2.1/1|Nova Prime\n"
    "entry|2|exo|1.1.1/1.2.1/2|Ashfall Haven\n"
)


class FakeSQStore:
    """In-memory SQ: select reads a scroll, insert appends to it."""

    def __init__(self):
        self.scrolls = {gateway.REGISTRY_COORD: REGISTRY}
        self.inserts = []  # (coord, text) — every write, for no-write checks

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
        if path == "/api/v2/version":
            return 200, b"0.6.0"
        return 404, b""


class CollectCoordTests(unittest.TestCase):
    def test_coord_is_in_the_fresh_volume_3_band(self):
        c = gateway.collection_coord("someone@example")
        self.assertTrue(gateway.COORD_RE.match(c), c)
        self.assertTrue(c.startswith("3."), c)

    def test_coord_is_deterministic_and_distinct(self):
        self.assertEqual(gateway.collection_coord("alice"),
                         gateway.collection_coord("alice"))
        self.assertNotEqual(gateway.collection_coord("alice"),
                            gateway.collection_coord("bob"))

    def test_current_ee_matches_the_house_formula(self):
        # EE 1 = unix 1795327200; EE = floor((t - base)/420) + 1.
        self.assertEqual(gateway.current_ee(1795327200), 1)
        self.assertEqual(gateway.current_ee(1795327200 + 420), 2)


class CollectHttpTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.server = ThreadingHTTPServer(("127.0.0.1", 0), gateway.Handler)
        cls.port = cls.server.server_address[1]
        cls.thread = threading.Thread(target=cls.server.serve_forever, daemon=True)
        cls.thread.start()

    @classmethod
    def tearDownClass(cls):
        cls.server.shutdown()

    def setUp(self):
        self.sq = FakeSQStore()
        self._orig = gateway.sq_request
        gateway.sq_request = self.sq
        gateway._registry_cache["entries"] = {}
        gateway._registry_cache["expires"] = 0.0
        gateway._insert_log.clear()

    def tearDown(self):
        gateway.sq_request = self._orig

    def post_collect(self, obj, token=None, raw_headers=None):
        conn = http.client.HTTPConnection("127.0.0.1", self.port, timeout=5)
        headers = {"Content-Type": "application/json"}
        if token:
            headers["Authorization"] = "Bearer " + token
        if raw_headers:
            headers.update(raw_headers)
        conn.request("POST", "/api/v2/collect", json.dumps(obj), headers)
        r = conn.getresponse()
        body = r.read()
        conn.close()
        return r.status, json.loads(body.decode("utf-8"))

    def token(self, sub):
        return gateway.mint_token(sub, sub)

    def test_first_collect_writes_and_returns_grant(self):
        status, a = self.post_collect({"character": "theia"},
                                      token=self.token("alice-1"))
        self.assertEqual(status, 200)
        self.assertTrue(a["ok"])
        self.assertEqual(a["status"], "collected")
        self.assertEqual(a["character"], "theia")
        self.assertEqual(a["realm"], "Nova Prime")
        self.assertEqual(a["ee"], gateway.current_ee())
        coord = gateway.collection_coord("alice-1")
        text = self.sq.scrolls[coord]
        lines = text.strip().split("\n")
        self.assertEqual(lines[0], "collection-of|alice-1")
        self.assertEqual(lines[1], "collected|theia|Nova Prime|%d" % a["ee"])

    def test_second_collect_is_already_home_and_writes_nothing(self):
        tok = self.token("alice-1")
        _, first = self.post_collect({"character": "theia"}, token=tok)
        coord = gateway.collection_coord("alice-1")
        before = self.sq.scrolls[coord]
        writes_before = len(self.sq.inserts)
        status, a = self.post_collect({"character": "theia"}, token=tok)
        self.assertEqual(status, 200)
        self.assertEqual(a["status"], "already-home")
        self.assertEqual(a["ee"], first["ee"])  # the original EE
        self.assertEqual(self.sq.scrolls[coord], before)
        self.assertEqual(len(self.sq.inserts), writes_before)

    def test_unknown_character_refused_no_write(self):
        status, a = self.post_collect({"character": "forged-nobody"},
                                      token=self.token("alice-1"))
        self.assertEqual(status, 404)
        self.assertFalse(a["ok"])
        coord = gateway.collection_coord("alice-1")
        self.assertNotIn(coord, self.sq.scrolls)
        self.assertEqual(self.sq.inserts, [])

    def test_no_token_is_401(self):
        status, a = self.post_collect({"character": "theia"})
        self.assertEqual(status, 401)
        self.assertFalse(a["ok"])
        self.assertEqual(self.sq.inserts, [])

    def test_forged_token_is_401(self):
        status, a = self.post_collect({"character": "theia"},
                                      token="npt1.forged.forged")
        self.assertEqual(status, 401)
        self.assertEqual(self.sq.inserts, [])

    def test_two_identities_collect_independently(self):
        _, a = self.post_collect({"character": "theia"},
                                 token=self.token("alice-1"))
        _, b = self.post_collect({"character": "theia"},
                                 token=self.token("bob-2"))
        self.assertEqual(a["status"], "collected")
        self.assertEqual(b["status"], "collected")
        ca, cb = (gateway.collection_coord("alice-1"),
                  gateway.collection_coord("bob-2"))
        self.assertNotEqual(ca, cb)
        self.assertIn("collection-of|alice-1", self.sq.scrolls[ca])
        self.assertIn("collection-of|bob-2", self.sq.scrolls[cb])
        # The first identity's scroll is untouched by the second's.
        self.assertNotIn("bob-2", self.sq.scrolls[ca])

    def test_queued_claim_lands_with_landing_ee_and_echoes(self):
        status, a = self.post_collect({"character": "exo", "queued": True},
                                      token=self.token("alice-1"))
        self.assertEqual(status, 200)
        self.assertEqual(a["status"], "collected")
        self.assertTrue(a["queued"])
        self.assertEqual(a["ee"], gateway.current_ee())
        self.assertEqual(a["realm"], "Ashfall Haven")

    def test_realm_comes_from_registry_never_the_client(self):
        status, a = self.post_collect(
            {"character": "theia", "realm": "Forged Realm"},
            token=self.token("alice-1"))
        self.assertEqual(status, 200)
        self.assertEqual(a["realm"], "Nova Prime")

    def test_header_mismatch_is_refused_and_never_written(self):
        coord = gateway.collection_coord("alice-1")
        self.sq.scrolls[coord] = "collection-of|mallory-9\n"
        status, a = self.post_collect({"character": "theia"},
                                      token=self.token("alice-1"))
        self.assertEqual(status, 403)
        self.assertFalse(a["ok"])
        self.assertEqual(self.sq.scrolls[coord], "collection-of|mallory-9\n")
        self.assertEqual(self.sq.inserts, [])


if __name__ == "__main__":
    unittest.main()
