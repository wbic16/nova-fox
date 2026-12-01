"""Telemetry lane tests (EE 1652, F-GAME-115..118).

The HTTP legs run against a real gateway Handler on a loopback port
with sq_request replaced by a capturing fake — the pattern
test_gateway.py's LicenseHttpTests established. The record of truth
is the scroll the handler hands SQ: these tests pin its coordinate,
its header, and the whole-batch refusal rules.
"""
import http.client
import json
import os
import sys
import tempfile
import threading
import unittest
from http.server import ThreadingHTTPServer

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gateway

SID = "a1b2c3d4e5f6"
SESSION = f"v=1 sid={SID} t=12 k=session ee=1648 loader=full class=PLAYER num=-"
DEATH = f"v=1 sid={SID} t=9000 k=death realm=nova x=38.3 y=14.6 z=23.7 cause=guardian"
POS = f"v=1 sid={SID} t=5000 k=pos realm=nova x=8 y=6 z=8"


class FakeSQ:
    def __init__(self, status=200):
        self.status = status
        self.calls = []

    def __call__(self, method, path, body=None):
        self.calls.append((method, path, body))
        return self.status, b"{}"


class TelemetryHttpTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls._tmp = tempfile.mkdtemp(prefix="telemetry-test-")
        gateway.TELEMETRY_RATE_FILE = os.path.join(cls._tmp, "rate.json")
        gateway.TELEMETRY_SEQ_FILE = os.path.join(cls._tmp, "seq.json")
        cls._sq_orig = gateway.sq_request
        cls.server = ThreadingHTTPServer(("127.0.0.1", 0), gateway.Handler)
        cls.port = cls.server.server_address[1]
        cls.thread = threading.Thread(target=cls.server.serve_forever, daemon=True)
        cls.thread.start()

    @classmethod
    def tearDownClass(cls):
        cls.server.shutdown()
        gateway.sq_request = cls._sq_orig

    def setUp(self):
        self.fake = FakeSQ()
        gateway.sq_request = self.fake
        gateway.telemetry_rate_reset()
        self._per_ip = gateway.TELEMETRY_PER_IP_HOUR

    def tearDown(self):
        gateway.TELEMETRY_PER_IP_HOUR = self._per_ip

    def post_raw(self, raw, path="/api/v2/telemetry"):
        conn = http.client.HTTPConnection("127.0.0.1", self.port, timeout=5)
        conn.request("POST", path, raw, {"Content-Type": "application/json"})
        r = conn.getresponse()
        body = r.read()
        conn.close()
        return r.status, body

    def post(self, obj):
        status, body = self.post_raw(json.dumps(obj))
        return status, json.loads(body.decode("utf-8"))

    def batch(self, events, ee=1648, sid=SID):
        return {"v": 1, "sid": sid, "ee": ee, "events": events}

    def test_valid_batch_becomes_one_scroll(self):
        status, a = self.post(self.batch([SESSION, POS, DEATH]))
        self.assertEqual(status, 200)
        self.assertTrue(a["ok"])
        self.assertEqual(a["n"], 3)
        self.assertEqual(a["seq"], 1)
        self.assertEqual(len(self.fake.calls), 1)
        method, path, body = self.fake.calls[0]
        self.assertEqual(method, "POST")
        self.assertIn("p=nova-phox-telemetry", path)
        self.assertIn("c=1.1648.1/1.1.1/1.1.1", path)
        text = body.decode("utf-8")
        self.assertTrue(text.startswith("batch ee=1648 sid=%s n=3 recv=" % SID))
        self.assertIn(SESSION + "\n", text)
        self.assertIn(DEATH + "\n", text)

    def test_seq_increments_per_build_and_restarts_per_build(self):
        self.post(self.batch([POS]))
        status, a = self.post(self.batch([POS]))
        self.assertEqual(a["seq"], 2)
        status, a = self.post(self.batch([POS], ee=1650))
        self.assertEqual(a["seq"], 1)
        self.assertIn("c=1.1650.1/1.1.1/1.1.1", self.fake.calls[-1][1])

    def test_off_schema_kind_refused_whole_no_scroll(self):
        bad = f"v=1 sid={SID} t=1 k=keystroke keys=wasd"
        status, _ = self.post(self.batch([POS, bad]))
        self.assertEqual(status, 422)
        self.assertEqual(self.fake.calls, [])

    def test_sid_mismatch_refused(self):
        other = POS.replace(SID, "ffffffffffff")
        status, _ = self.post(self.batch([other]))
        self.assertEqual(status, 422)
        self.assertEqual(self.fake.calls, [])

    def test_free_text_in_value_refused(self):
        bad = f"v=1 sid={SID} t=1 k=error msg=hello world"
        status, _ = self.post(self.batch([bad]))
        self.assertEqual(status, 422)
        self.assertEqual(self.fake.calls, [])

    def test_too_many_events_refused(self):
        status, _ = self.post(self.batch([POS] * 41))
        self.assertEqual(status, 422)
        self.assertEqual(self.fake.calls, [])

    def test_oversized_body_refused_before_recording(self):
        status, _ = self.post_raw("x" * (gateway.TELEMETRY_MAX_BODY + 1))
        self.assertEqual(status, 413)
        self.assertEqual(self.fake.calls, [])

    def test_per_ip_hold_refuses_before_recording(self):
        gateway.TELEMETRY_PER_IP_HOUR = 2
        self.assertEqual(self.post(self.batch([POS]))[0], 200)
        self.assertEqual(self.post(self.batch([POS]))[0], 200)
        status, _ = self.post(self.batch([POS]))
        self.assertEqual(status, 429)
        self.assertEqual(len(self.fake.calls), 2)

    def test_sq_failure_is_503_and_no_scroll_claimed(self):
        gateway.sq_request = FakeSQ(status=500)
        status, a = self.post(self.batch([POS]))
        self.assertEqual(status, 503)
        self.assertFalse(a["ok"])

    def test_anomaly_line_with_path_is_on_schema(self):
        line = (f"v=1 sid={SID} t=7000 k=anomaly etype=entity-solid kind=guardian "
                "id=7 realm=nova x=60 y=6 z=35 path=58,33;59,34;60,35")
        status, _ = self.post(self.batch([line]))
        self.assertEqual(status, 200)


class TelemetryValidatorTests(unittest.TestCase):
    def test_numeric_fields_must_be_numeric(self):
        bad = f"v=1 sid={SID} t=1 k=pos realm=nova x=abc y=2 z=3"
        self.assertFalse(gateway.telemetry_line_ok(bad, SID))
        self.assertTrue(gateway.telemetry_line_ok(POS, SID))

    def test_captured_play_lines_are_on_schema(self):
        # Verbatim lines from the EE 1657 shaft proof: the perf line's
        # digit-bearing field names (p10/p50/p95) were refused by the
        # first gateway regex — the batch that carried them (and an
        # anomaly) was dropped whole. Never again.
        for ln in (
            "v=1 sid=%s t=55059 k=anomaly etype=entity-solid kind=surface id=5 realm=nova x=35.9 y=14 z=25.1 path=16,25;16,22;16,19;16,16;16,13;17,11" % SID,
            "v=1 sid=%s t=60001 k=perf realm=nova frames=570 p10=6 p50=10 p95=30 long=487" % SID,
        ):
            self.assertTrue(gateway.telemetry_line_ok(ln, SID), ln)

    def test_field_order_is_the_schema(self):
        bad = f"v=1 sid={SID} t=1 k=pos x=1 realm=nova y=2 z=3"
        self.assertFalse(gateway.telemetry_line_ok(bad, SID))


if __name__ == "__main__":
    unittest.main()
