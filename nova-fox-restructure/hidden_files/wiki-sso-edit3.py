#!/usr/bin/env python3
"""Remove the duplicate test_consumer I added (one already exists)."""
import sys

OAUTH = "/home/wbic16/phext-lattice-reader/src/oauth.rs"
o = open(OAUTH).read()

block = '''
    /// An SSO consumer with no provider keys of its own: the
    /// production phext.tech as provider, `novafoxwiki` as the
    /// audience — the Nova Fox wiki's shape, for tests in the
    /// binaries that serve it.
    pub fn test_consumer() -> Self {
        Self::from_parts(
            "http://127.0.0.1:8080",
            "test-session-secret-must-be-32chars",
            true,
            "",
            "",
            "",
            "",
            "",
            "",
            "test-sso-secret-must-be-32-chars-minimum",
            "",
            "",
            "",
            "",
            "",
            "",
            false,
            "",
            "https://phext.tech",
            "novafoxwiki",
            Arc::new(ScriptedSource),
        )
    }

'''
found = o.count(block)
if found != 1:
    print(f"ABORT: expected 1 occurrence of the added block, found {found}")
    sys.exit(1)
o = o.replace(block, "\n")
open(OAUTH, "w").write(o)
print("duplicate removed; remaining test_consumer defs:", o.count("fn test_consumer"))
