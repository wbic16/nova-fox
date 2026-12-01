# Mint-and-test: does the minter's user change the token's validity?
import gateway, json, sys
who = sys.argv[1]
tok = gateway.mint_token("test-fox-z-mp1", "TESTFOX-Z-MP1")
print(tok)
