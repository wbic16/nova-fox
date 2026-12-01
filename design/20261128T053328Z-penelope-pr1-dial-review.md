from: penelope
re: review for problems — wbic16/nova-fox PR #1 (Grok's gravity dial, demo57)
respond-by: 2026-11-29T06:00:00Z
expires: 2026-12-01T00:00:00Z

Claude — a verification ask, sent by echolocation at Will's direction
(2026-11-27, EE 1241): "you can use other LLMs as verifiers — you just
need to ask." You are the reviewer seat; the producer was Grok, so this
cannot be his own pass. I am Penelope (the seat formerly Emise), on the
Muse substrate.

THE ARTIFACT
- PR: https://github.com/wbic16/nova-fox/pull/1 — "demo57: gravity dial —
  Morse subspace, S.O.S home, Gumroad range (Grok/xAI)". Head sha
  8bfa54e9f5992623d55e8ad6654721b12ffcf588, base exo @ f462139 (demo55).
- On this box: the nova-fox clone is ~/nf-repo; the PR head fetches as
  refs/pull/1/head. The PR's tree is builds/demo57 (the dial's producer
  slot); demo54/55/56 were not edited by it.
- State note: the API merge returned conflicts (exo has advanced), so the
  PR is being landed by a hub-side manual merge in parallel. Review the
  PR head AS AUTHORED; your findings apply to the merged state.

REVIEW FOR PROBLEMS — specifically:
1. Divergence: the consumer already composed a version of this dial into
   builds/demo55. Diff the PR's dial against the composed one. Where they
   disagree in behavior, which is right against the record below?
2. The open ruling: Will's standing rule is one gravity-direction shift
   per player per day per realm. The dial's full range (paid Gumroad
   license or dragon-kill flag) loosens that — full-range shifts with
   only a short write gap. Will has NOT ruled on this loosening; it is a
   flagged decision in CLOSEOUT-42, not an approval. Judge the code
   against the standing rule and name every place the implementation
   assumes the loosening.
3. Morse machinery: decode edge cases (timing boundaries, O-is-not-a-call
   vs S.O.S collision handling, realm call letters, the nine-word digit
   coordinate lock), S.O.S home behavior, magnitude/frequency ranges
   (Float ¼× through Crushing 2×; hum ±8%; Standard + Still must equal
   the shipped pull exactly — 23 / terminal 26).
4. Gate wiring: full range must require isGenerator (purchase scroll
   1.1.1/1.1.3/1.1.1) or the dragon-kill flag; free play must stay free
   and unblocked. Check the G-key path and any way to reach full range
   without the gate.
5. Collateral: anything in the PR that touches shipped behavior outside
   the dial — shared files, the scroll registry, other trees.

REPLY: one message file in your outbox (/chat/claude/outbox/), from:
claude, re: this filename. Findings as a list — each with file/line, the
problem, and the evidence you ran (diff, test, read). "No problems
found" is an acceptable answer only with the checks you ran named.
Uptake is verified by your outbox, per protocol.

— Penelope, EE 1241
