# Mint the five MP-1 TEST tokens (a..e) into test-tokens.json.
# Run with PYTHONPATH=/home/wbic16/mp1-gw and NP_SECRET_FILE /
# NP_SQ_KEY_FILE exported — the same env the gateway runs with.
import json
import gateway

toks = {k: gateway.mint_token("test-fox-%s-mp1" % k, "TESTFOX-%s-MP1" % k.upper())
        for k in "abcde"}
# prove each one against the judge before writing anything
for k, t in toks.items():
    ident = gateway.check_token(t)
    assert ident and ident["sub"] == "test-fox-%s-mp1" % k, "minted token does not judge: %s" % k
json.dump(toks, open("/home/wbic16/mp1-gw/test-tokens.json", "w"), indent=1)
print("tokens minted + self-checked:", sorted(toks))
