#!/usr/bin/env python3
"""Synthetic-identity collect proof for the rebuilt roster (EE 1339/1340).

Runs ON awsbox. Mints a game token for a clearly synthetic identity
using the deployed gateway module + its env, collects ONE new-roster
character (orai) through the PUBLIC route, collects again
(already-home, scroll byte-identical), then restores the synthetic
collection scroll to its pre-state and proves it by hash. Prints
evidence lines only — never the token or any key.
"""
import hashlib
import json
import os
import sys
import urllib.request

os.chdir(os.path.expanduser("~/nova-phox"))
for ln in open("gateway.env"):
    ln = ln.strip()
    if ln and "=" in ln and not ln.startswith("#"):
        k, v = ln.split("=", 1)
        os.environ.setdefault(k, v)
sys.path.insert(0, ".")
import gateway  # noqa: E402  (deployed module; reads env at import)

SUB = "roster-probe-synthetic-ee1340"
CHAR = "orai"
PUBLIC = "https://phext.tech/api/v2/collect"


def sha(b):
    return hashlib.sha256(b).hexdigest()


def sq(method, path, body=None):
    return gateway.sq_request(method, path, body)


def select(coord):
    st, b = sq("GET", "/api/v2/select?p=%s&c=%s" % (gateway.PHEXT, coord))
    assert st == 200, st
    return b


def post_collect(token):
    req = urllib.request.Request(
        PUBLIC, method="POST",
        data=json.dumps({"character": CHAR}).encode())
    req.add_header("Content-Type", "application/json")
    req.add_header("Authorization", "Bearer " + token)
    try:
        with urllib.request.urlopen(req, timeout=20) as r:
            return r.status, json.loads(r.read().decode())
    except urllib.error.HTTPError as e:
        return e.code, json.loads(e.read().decode())


coord = gateway.collection_coord(SUB)
print("synthetic-sub|%s" % SUB)
print("collection-coord|%s" % coord)
pre = select(coord)
print("pre-state-sha256|%s" % sha(pre))
print("pre-state-bytes|%d" % len(pre))

token = gateway.mint_token(SUB, SUB)
st1, a1 = post_collect(token)
print("collect-1|http=%d|%s" % (st1, json.dumps(a1, sort_keys=True)))
mid = select(coord)
print("after-collect-1-sha256|%s" % sha(mid))
st2, a2 = post_collect(token)
print("collect-2|http=%d|%s" % (st2, json.dumps(a2, sort_keys=True)))
after2 = select(coord)
print("after-collect-2-sha256|%s" % sha(after2))
print("scroll-identical-after-replay|%s" % (after2 == mid))

# Cleanup: restore the scroll to its exact pre-state bytes.
st, _ = sq("POST", "/api/v2/update?p=%s&c=%s" % (gateway.PHEXT, coord),
           pre)
print("cleanup-update|http=%d" % st)
post = select(coord)
print("post-cleanup-sha256|%s" % sha(post))
print("cleanup-restored|%s" % (post == pre))
ok = (a1.get("status") == "collected" and a2.get("status") == "already-home"
      and a2.get("ee") == a1.get("ee") and after2 == mid and post == pre)
print("probe|%s" % ("PASS" if ok else "FAIL"))
