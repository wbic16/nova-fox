#!/bin/bash
# Drop the stray blank line in oauth.rs, commit, push.
set -eu
cd ~/phext-lattice-reader
python3 - <<'PYEOF'
path = "src/oauth.rs"
s = open(path).read()
old = "    }\n\n\n    pub fn closed() -> Self {"
assert s.count(old) == 1, s.count(old)
open(path, "w").write(s.replace(old, "    }\n\n    pub fn closed() -> Self {"))
print("blank line removed")
PYEOF
git diff --stat
git add src/bin/phext_edit.rs src/oauth.rs
git commit -m "SSO sign-in: the consumer's sign-in links route through the phext.tech handoff

On an SSO consumer (the Nova Fox wiki's shape) no local OAuth
provider is configured, so every static sign-in link the shell
and the reader carried was a dead end: the reader's Sign in led
to the shell, whose banners and intro named the instance's own
/api/auth/* endpoints, which answer 'Sign-in is not set up yet.'
The handoff itself was fully wired - audience, shared secret,
provider target - and the session view already advertised it;
only the links never pointed at it.

The reader's Sign in now goes straight at the provider endpoint
for the instance's audience when one is configured (the book as
the return), and the shell is served with its static sign-in
spans - the demo and wiki banners, the intro's provider row -
replaced by the same door on a consumer. Non-consumers are
served byte-for-byte as before. Four tests pin the wiring:
the href choice, the consumer shell, the untouched
non-consumer shell, and a full consumer wiki round trip."
git log --oneline -1
git push origin emise/sso-signin
git ls-remote origin emise/sso-signin
