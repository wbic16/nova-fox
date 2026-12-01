# Wiki front image — removal + replacement — RESULT

**EE 1535 · 2026-11-29 · chat-directed item (Will's instruction), outside the dev-loop line.**
**State in one line: DONE and verified on the loopback surface — the
exo-dreams heart image is out of the wiki book and out of the source
repo, and the PG-13 replacement (lone fox beneath the fractured Nova
Heart) sits in the exact slot it occupied, under "A world is broken.
You are the fox.", which stays.**

---

## The instruction

Will (chat stamps EE ~1537 / ~1540; formula EE 1535 at execution):
"remove this image from the wiki" — the image shown under the line
"A world is broken. You are the fox." (two figures with raised joined
hands and a glowing heart, starfield background) — then place "a new,
PG-13 friendly replacement" in the same slot on the same page.
Replacement supplied by Penelope, generated + visually verified:
`~/workspace/nova-fox/wiki-images/media-generation-nova-fox-wiki-replacement-0-e7d239c6-3fbb-4299-8d89-6ac556ced07d.webp`
— 570,524 B, sha256 0dcf440d4684554b9bc87c0bef2e383d39e02e41e351d76c19023cf853f08cbb
(a lone fox from behind on a ridge, looking up at a fractured heart
of braided golden light in a deep-blue starfield; no people). Hash
re-verified at every hop (this VM → hub → awsbox).

## The image, identified by content

The wiki front page (wiki.phext scroll 1.1.1/1.1.1/1.1.1) carries
exactly two image embeds:

1. the Gumroad cover — media slot 9.9.9/9.9.9/1.1.2, at the top of
   the page — **not** the target, untouched;
2. directly under "A world is broken. You are the fox.":
   `![The Nova Fox heart — braided light, from exo-dreams](![image.jpg](/api/media/9.9.9/9.9.9/1.1.1))`
   — media slot 9.9.9/9.9.9/1.1.1, metadata
   {"bytes":22252,"content_type":"image/jpeg","name":"image.jpg"}.

Slot 1's payload decodes to sha256
c9afbd5ffb4478ffdaf93db1dc9aa96afd5d486c04894cec130a5c459231bdbb —
byte-identical to `nova-fox/nova-fox-heart.jpg` in wbic16/wikibox
("the front page's heart image (the exo-dreams declaration,
downscaled)" — README). That is the image Will named.

## What was done

**Book surgery (hub, the EE 1243 implode/explode recipe — the wiki's
own media mechanism):** payload scrolls hold
`phext-binary:1:base64` + base64 bytes at 9.9.9/9.9.9/1.1.N, metadata
JSON at 9.9.9/9.9.9/1.2.N. Checks run before any write: deployed
book sha256 022b0937… matched the pulled copy; canonical
implode(explode(book)) == deployed bytes; slot 1 decoded to the
heart of record. Then, in one rebuilt book:

- front scroll: the heart embed line replaced in place by
  `![A fox beneath the fractured Nova Heart — braided golden light in a deep-blue starfield](![nova-fox-front.webp](/api/media/9.9.9/9.9.9/1.1.1))`
  — same slot, same position under the line; text invariant asserted
  (embed lines stripped, old front == new front byte-for-byte);
- slot 1 payload → the replacement webp; slot 1 metadata →
  {"bytes":570524,"content_type":"image/webp","name":"nova-fox-front.webp"};
- asserted: the other 13 scrolls byte-identical (cover payload +
  metadata included), the decoded slot 1 == the replacement's
  sha256, and the old heart's base64 nowhere in the new book.

New book: 1,602,978 B, sha256
96fbc827122e2fdd1b6ddde74b47c4cdb391b0d4e6c69cb8a516ca796b91970c.

**Source repo (wbic16/wikibox@exo cd001b8 → dde867e, pushed,
ls-remote verified):**

- `nova-fox/build-wiki.py` — FRONT embed swapped to the replacement
  (the builder's FRONT is the front page's source of record);
- `nova-fox/nova-fox-front.webp` — added (the replacement bytes);
- `nova-fox/nova-fox-heart.jpg` — removed (git rm). Its only other
  in-repo reference was `verify-hub.py`'s QC upload fixture for this
  same media slot; the fixture was repointed to the replacement
  (image/webp, new alt line, check renamed), so no repo path can
  reintroduce the old image;
- `README.md` — the heart bullet replaced by the front-webp bullet;
- `nova-fox/launch/RUNBOOK.md` — src/ line updated + a dated
  front-image note under the imagery standard recording the removal,
  the replacement, and Will's instruction;
- builder-sync proof: the repo builder reproduces all 12 text
  scrolls of the new deployed book byte-for-byte (the EE 1243
  proof pattern).

**Deploy (awsbox, no sudo):** service stopped → current book backed
up to `~/nova-fox-wiki/data/wiki.phext.bak-ee1535` → new book
installed (mode 0600 restored) → `src/` synced with the repo
(builder updated, webp added, heart jpg deleted) → service
restarted, active.

## Verification (loopback 127.0.0.1:8082 — the wiki's live medium today)

Before: book 871,894 B / sha256 022b0937…; shell img tags = cover +
heart (alt "The Nova Fox heart — braided light, from exo-dreams").

After (EE 1535, evidence class: live probes + read-back):

- `GET /api/wiki/status` → 200 — 16 scrolls, 1,602,978 B, dirty:false
- `GET /api/scroll?name=wiki&coord=1.1.1/1.1.1/1.1.1` → the line
  "A world is broken. You are the fox." present; `nova-fox-front.webp`
  referenced; `image.jpg` 0 occurrences; old heart alt 0 occurrences
- `GET /wiki/` img tags → slot 1.1.2 cover (original alt, unchanged)
  + slot 1.1.1 with alt "A fox beneath the fractured Nova Heart —
  braided golden light in a deep-blue starfield"
- `GET /api/wiki/media/9.9.9/9.9.9/1.1.1` → 200, Content-Type
  image/webp, 570,524 B, sha256 0dcf440d… (RIFF/WEBP magic) — the
  replacement, served from the slot the heart occupied
- `GET /api/wiki/media/9.9.9/9.9.9/1.1.2` → 622,811 B, sha256
  4509036b… — the cover, untouched
- Feedback scroll (1.1.1/1.1.3/1.1.1) reads back intact

The public https://fox.phext.io/wiki/ leg still waits on Will's
EE 1531 sudo step (`bash ~/nova-fox-wiki-launch/install.sh`); when it
flips, it serves this book.

## Where else the removed image appears

Nowhere else in the wiki: one embed, on one page, backed by one
media slot. It survives only in non-served places — wikibox git
history, the awsbox book backups (wiki.phext.bak-ee1535 and older),
and its exo-dreams origin outside the wiki.

## Evidence files (this directory)

recon1.sh / recon2.sh (awsbox recon), hub-prep1.sh / hub-read1.sh
(hub state + identity), hub-build2.sh (book surgery + assertions),
hub-repo3.sh (repo edits + sync proof + push), hub-push4.sh +
awsbox-deploy5.sh (deploy), awsbox-verify6.sh (loopback probes).
