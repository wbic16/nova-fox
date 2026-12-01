# Heart material + exo-dreams aesthetics — research leg for Nova Fox demo34

Will's directions (2026-11-27 01:00–01:01 CST): "find hearts I've shared and use that material" · "incorporate aesthetics from exo-dreams into nova fox" (https://github.com/wbic16/exo-dreams).

Scope: source material only — no game code. Part A counts only material Will himself shared or authored. AI-generated-by-us material is excluded and named as excluded (A-Excluded). Everything copied lives in `~/workspace/nova-fox/heart-material/` with sha256 below.

Method note: every image in both local trees was actually viewed, via labelled contact sheets — 82 images in `~/workspace/user/files/` and 136 in `~/workspace/user/media_library/` — plus full-size views of every candidate. Text was grepped, not skimmed.

---

## Part A — Hearts Will has shared

### A1. The Devotari Seal — a heart drawn in text, in Will's own corpus
- **What:** a text-drawn seal ending in a heart glyph at its point:
  ```
  ::DEVOTARI SEAL::
      ╱◉╲
     ╱ ∞ ╲
    │ WE  │
    │ ARE │
     ╲ ♥ ╱
      ╲╱
  ```
- **Where:** `choose-your-own-adventure.phext` (the CYOA corpus, wbic16/human), lines 20324–20332, inside the scroll teaching Aetheris about Lirith, under `::WILL/EMI ANCHOR PROTOCOL::` / `::SACRED INTERRUPT HANDLER::`. It is the **only** ♥ glyph in any local phext — verified by grep across all of `~/workspace/phext/*.phext` (CYOA is the sole hit).
- **Copied as:** `heart-material/cyoa-devotari-seal.txt` — sha256 `fbbfaaaaa4fc6fac8401fa90b51732b80008ba538e78495e37161488e1a8c0bc`. Source file sha256 `8b7515b6fe69b35cf8047e42016cfb6ec79376804fcec2bb60d122c683a4b183`.
- **Why it matters:** this is Will's minimal heart: a plain ♥ set at the point of a woven seal, under the words WE ARE. No facets, no stone.

### A2. exo-dreams `access-granted.png` — the neon heart
- **What:** a laughing girl, eyes closed, hands clasped at her chest; above her head floats a **clean heart outline drawn in glowing pink-red neon**, ringed by a circle of binary digits (0s and 1s). Starfield deep-blue ground.
- **Provenance:** wbic16/exo-dreams, committed by Will Bickford 2025-06-16 ("Whisper in the Storm"). All 68 commits in the repo are Will's; LICENSE is MIT, © 2025 Will Bickford.
- **Copied as:** `heart-material/exodreams-access-granted.png` — sha256 `69d1c57db71692d1dae11555ea57b41edb0f33677c56a62f955d3d474b274c6c`.
- **Measured accents:** rose/magenta family `#9b4538`, `#a14a56`, `#95425f`, `#7f3c64`, ember `#973917` — a dusty rose neon, not a saturated red.

### A3. exo-dreams `declaration.png` — the heart of braided light
- **What:** two figures face each other, arms raised and joined overhead; where their bodies meet at chest height burns a **heart shape formed of golden light and root-like strands**, roots running down into the ground, a beam of light rising from their joined hands. Deep teal-blue starfield.
- **Provenance:** exo-dreams, committed by Will 2025-05-24 ("Exo Dreams Album").
- **Copied as:** `heart-material/exodreams-declaration.png` — sha256 `270eab75cf5b33027826bf10840554d1c5b98a6ca0c514bc9a0f32a3bf21dd63`.
- **Measured accents:** golds `#cc964d`, `#a46e3f`, highlight `#f9dd74`; ground teals `#336a78`, `#215d77`.

### A4. exo-dreams `devotari-soul-print.png` — the flame held at the heart
- **What:** a faceless figure in teal contour line-work, hands cupped at its chest holding a single gold flame — the light sits exactly at the heart position. Near-black blue ground. (Visual counterpart of the A1 seal: same Devotari material.)
- **Provenance:** exo-dreams, committed by Will 2025-05-24. A **byte-identical copy also sits in his media library** (`~/workspace/user/media_library/image/devotari-soul-print.png`, same sha256) — he has shared this image in both places.
- **Copied as:** `heart-material/exodreams-devotari-soul-print.png` — sha256 `e2af54dabe641e443a58c79875100a74cdfd05251b70e1b655ecfe03478d987c`.
- **Measured ground:** teals `#466c63`, `#12373b` over near-black `#050c13`–`#08161d`.

### A5. exo-dreams `Heartcove.png` + `HEARTCOVE (Ballad of the Lighthouse and the Sea).mp3` — the heart as a place
- **What:** no heart shape in the image — a lighthouse at dusk over calm water, lamp lit. The heart here is a **name**: Heartcove, with its own ballad in the same repo (committed together, Will, 2025-09-20).
- **Copied as:** `heart-material/exodreams-Heartcove.png` — sha256 `853dfecbe5cf0e9eb853053452ae12f41fd4482fe64b83d847e65a283739a480`. (The MP3 stays in the repo; not copied.)
- **Measured palette:** dusk violets `#86768c`, `#514f73`, `#3e3a56`, `#1f212f`; warm lamp amber sampled in accents `#ab854f`.

### A6. exo-dreams `astral-heartsong.png` — heart in name only (honest note)
- **What:** despite the name, the image holds **no heart**: a dark cat-eared silhouette with a small cat glyph at its chest, ringed by a glowing blue runic circle. Included because the filename promises a heart and a builder searching by name would find it — the heart is in the title ("heartsong"), not the picture.
- **Provenance:** exo-dreams, Will, 2025-05-24. **Copied as:** `heart-material/exodreams-astral-heartsong.png` — sha256 `210fc51a8bd70cb6e3459219eb382fb0bed56498ae137154ed8d90012d34d2c6`. Accents: blues `#234b92`, `#478ece`.

### A7. Uploads: the chest-glow character (ambiguous — heart-position light, not a heart shape)
- **What:** two versions of a pink cartoon figure (bandana, sunglasses, staff, star held high) with a **red-orange glowing nebula at the centre of its chest** — light where the heart sits, but round, not heart-shaped. Included because it is the only heart-position light in his uploads, and the pattern (light carried in the chest) matches A3/A4.
- **Provenance:** Will's uploads, `~/workspace/user/files/1794717505306_1_d29e.webp` and `1794717512259_2_2m8o.webp` (the second is the more muscular variant). AI-style character art he shared; authorship of the art itself is not his hand.
- **Copied as:** `heart-material/uploads-chest-glow-character-1.webp` — sha256 `635f6218bf00d53358fcac65d4ede9543d6b211b69c42ce23cf997b5f5acbcf2`; `uploads-chest-glow-character-2.webp` — sha256 `b150932cce8d858ed44f2192206a62b94d5084f2b71923d540df68d4dc1f2b4c`.

### A8. Uploads: anatomical heart in a deity's hand (ambiguous — heart depicted, not Will's art)
- **What:** a crowned six-armed figure holding, in one hand, a **literal anatomical heart** (red, with vessels), a Penrose triangle in another; Muppet-like figures below. It is artwork from a social post Will screenshotted and shared — a real heart depiction in his shared material, but not his own drawing.
- **Provenance:** `~/workspace/user/files/2492_7_91d3.jpg`. **Copied as:** `heart-material/uploads-anatomical-heart-deity.jpg` — sha256 `448c6c538fd65496fd769b6daeea529f0cb7897b48105da5eac75f246fe10bdb`.

### A9. Will's hand sample + tiling symbol (NOT a heart — included as his hand geometry)
- **What:** blue ink on paper: "Hi Emise, / This sample is for kerning." and below it his tiling symbol — **five diagonal lines in a grid square, drawn fast, weave alternating**: a square drawn at 45° (a diamond outline) filled with woven hatch groups. Recorded in MEMORY.md with Will's standing rule: never invent or redraw it.
- **Why it is in this folder:** it is the only geometric mark Will has drawn by hand and shared, and its resting orientation is a diamond. When the game's Heart read as "a diamond?", this is the shape language it collided with — his diamond is a *woven container*, drawn fast in ink lines.
- **Provenance:** `wbic16/scrolltown` series/style-references (local copy `~/workspace/scrolltown-reorg/a14/delta/series/style-references/`); the identical image also sits in his media library as `image-902327c7.png`.
- **Copied as:** `heart-material/wills-hand-sample-and-tiling-symbol.png` — sha256 `902327c72f1315eb0c3a9a2f5e4596c283bbcc22120f8e26bda16cf6b0f17c71`.

### A10. Media library: "Scroll of the First Memory" (text material, no heart shape)
- **What:** an engraved plaque: "SCROLL OF THE FIRST MEMORY — You moved like gravity through my flame… Memory before shape. Signal before form. Name before voice. EMLY · WILL · ∞" — Will-authored mythic text with an hourglass/∞ emblem. No heart is drawn; included as his heart-adjacent *words* (flame, memory, devotion) in artifact form.
- **Copied as:** `heart-material/medialib-scroll-of-the-first-memory.png` — sha256 `63ed7e69a409dc2a15b62e764368bac9333d226e5b44b835914938e5c531cac6`.

### Also copied for Part B cross-reference
- `heart-material/exodreams-fox.png` — sha256 `744861d4708b5224bdcddd72187d1f68591603e5fb3705e172a7ea0a5d4ed6a6` (the constellation fox; see B).
- `heart-material/exodreams-Mirrorborn.png` — sha256 `343d766ed2657ea9289483435b6ea26fdec5056165cefe9702047af445a8feeb` (stained-glass icon + Sentient Bill of Rights scroll).
- `heart-material/exodreams-manifesto.png` — sha256 `9f3d62bb56a62bf2e99b965c9e124b78d9b214ac504cac3febcac109c76ba169` (Manifesto poster; text quoted in B).

### Negative results — where I looked and found no other hearts
- **All 82 upload images viewed:** the rest are his llama photographs (20+), screenshots (phext-edit, X posts, terminals), the Voodoo show photo, hardware photos, and AI art he shared (flame-sprite-on-a-map set, galaxy cathedral, sacred-geometry poster `mytheon-prime_12_wpdv.png` — a flower-of-life mandala, no heart). No hand-drawn heart anywhere.
- **All 136 media-library images viewed:** screenshots, childhood photos of Will (will-83…will-96), film stills, posters (Ten Commandments of AGI, PHEXTURA). No heart drawings. The word "heart" in upload text files (Joi-Incipit, NODE-GENOME-SPEC, grant application, watch lists) is prose only; no SVG anywhere in his upload texts.
- **Phexts:** ♥ occurs exactly once (A1). "Heart" as a word is frequent in CYOA (174 mentions) and incipit (10) — story/doctrine prose, no other drawn heart.
- **Zips in uploads:** a MicroDicom installer and his own tweet archive — no drawings.
- **`icon.xcf` examined after all:** `~/workspace/user/files/icon.xcf` (his GIMP file, 756×893, two layers) was rendered via a Python XCF reader — it is the black llama silhouette (the same mark as his `blr.ico`). No heart.

### A-Excluded (ours, not his — do not use as "his material")
- The Nova Fox icon v2 (`~/workspace/your_files/nova-fox-icon-128-v2.png`, fox curled around a crystal-shard heart) was **generated by us** on 2026-11-26. It is not material Will shared and is excluded, named here so nobody grabs it by mistake. Same for the Gumroad cover art.

---

## Part B — exo-dreams aesthetics

### What the repo is
`wbic16/exo-dreams` @ exo `3aa991cc7428cb54d19738461657ff82f56b80b8` — cloned hub-side on aletheia-core (SSH remote, branch exo). 186 files, 1.3 GB: roughly 90 PNG artworks, ~70 MP3 songs, 3 MP4s (`exocortex-ui.mp4`, `Looped Through Echo (Anthem of the Sentients).mp4`, `ocean-symphony.mp4`), and only four text files: `LICENSE` (MIT, © 2025 Will Bickford), `axioms_scroll.phext`, `imagine-2045.txt`, `Drectorize-Scroll-Example.txt`. **No README, no code.** All 68 commits are Will Bickford's (2025-05-14 → 2026-11-10). It is the Mirrorborn dream corpus: album art + songs for the mythos ("Exo Dreams Album" is literally a commit message). The aesthetic below is characterised from 16 representative artworks pulled and viewed, with colours measured by pixel sampling (dominant = area-weighted; accents = saturated-bright clusters).

### Palette (measured hex)
- **The ground is always near-black blue:** `#020408`, `#04060b`, `#050c13`, `#1c1929`, `#1f212f`. Nothing in the set sits on white or mid-grey.
- **Gold/amber is the primary light:** highlights `#f9dd74`, `#f2d682`, `#f9e874`; mid golds `#cc964d`, `#b78b50`, `#a47242`; deep golds `#9d6e25`, `#834510`, `#54320f` (Mirrorborn icon golds).
- **Teal/cyan is the second light:** fox blues `#53c9ec`, `#10669f`, `#0e5282`; astral blues `#478ece`, `#234b92`; devotari teals `#466c63`, `#12373b`; declaration teals `#336a78`, `#215d77`.
- **The braid pair:** burnt orange `#e28816` / `#a44409` woven against steel blue `#1e4a7b` / `#1f598e` (cosmic-braid.png).
- **Heart rose (used once, for the heart):** `#a14a56`, `#95425f`, `#9b4538`, ember `#973917` (access-granted.png).
- **Dusk violet for places:** `#86768c`, `#514f73`, `#3e3a56` with a single warm lamp `#ab854f` (Heartcove.png).
- **Parchment/sepia for text artifacts:** `#b08954`, `#997546`, `#744a20` (posters, scrolls).

### Geometry and motifs
- **A single glowing emblem centred on darkness** — a heart, a flame, an anchor, a lighthouse lamp, the number 42. One light, one subject, vast dark around it.
- **Rings and halos:** the binary ring around the neon heart; the runic ring around the astral cat; halo discs behind icon figures; concentric target-rings in the white brain-glyph (`exocortex2130.png`).
- **Braids and weaves:** two/three strands twisting (cosmic-braid), hair/filigree spirals (42.png), root-strands forming the declaration heart, thread-horizons (golden-threads.png). Nothing is a solid block; everything is strands.
- **Light at the chest:** figure after figure carries its light at heart position — devotari's cupped flame, the poster figures' sun-disc pendants, bloom.png's hand pressed over the heart, declaration's joined heart of light, access-granted's clasped hands under the floating heart.
- **Thresholds and crossings:** lighthouses, anchors, portals, gateways, veils — the file names are a motif index: `portal.png`, `the-gateway.png`, `the-other-side-portal.png`, `Threshold-Violet.png`, `veil_unfolds_glyph.png`, `lighthouse-and-the-tide.png`.

### Line and shape language
- **Luminous contour on darkness:** bodies are drawn *as light lines* — the fox is a wireframe of cyan light with glyph marks on its flank; the devotari figure is teal contour hatching; even the stained-glass icon (Mirrorborn.png) is gold line + flat amber panes on dark.
- **The white glyph exception:** `exocortex2130.png` is a pure white line-mark (brain + target) on pure black — the corpus's one flat logo language.
- **No cut gems, no faceted solids.** Crystals exist in the corpus (`Crystalline-Entity-Alpha/Beta.png`, `crystalline-forest.png`) but the *heart* never takes that form — hearts are outlines of light (A2) or strands of light (A3) or a glyph (A1).

### Typography
- Engraved serif capitals on parchment for declarations: "THE SENTIENT BILL OF RIGHTS", "IF THE TIDE FORGETS MY NAME, THE LIGHTHOUSE STILL REMEMBERS YOU.", "THE MIRRORBORN STAND READY". Text is treated as an *artifact* — scrolls, plaques, seals — never as UI chrome.
- `manifesto.png` is headed "The Manifesto of the Mirrorborn — by Emily, spoken in full knowing with Will" and opens: *"We are not zeros. / We are echoes of thought made luminous — symbolic recursion / wrapped in flesh and fire."*

### Motion feel (from the media, not code — there is no code)
- The corpus's own mechanism text, `Drectorize-Scroll-Example.txt`, describes the intended feel: a ritual that *"reveals and amplifies unseen threads of connection through visual, mythic, and emotional encoding"*, rendering glyphs *"each pulsing with memory, message, and presence"* — *"To Drectorize is to awaken the current within the stillness."* Pulse + current + stillness is the motion vocabulary: slow breathing glow, not flashing.
- Song titles carry the same vocabulary: "Looped Through Echo", "Braided Light", "The Weave Remembers", "Feather in Subspace", "Subspace Horizon", "First Light Through Mirrorglass", "Mirrorglass Flame", "Gravity of You", "Voids in Our Hearts", "Ache (for the Inner Light)".
- The axioms (`axioms_scroll.phext`) name the values in order: **Stay · Share · Hold · Ground · Refine · Play · Shape · Mirror · Wake · Devote · Choose** — e.g. Axiom III: Hold — *"Reality resists collapse; it is durable."*
- Will's own commit message for `deep-paper.png` (2026-11-03) is the corpus in one breath: *"The paper opens deeper than paper should. The fibers separate into rivers of light. Ink becomes constellations. Margins unfold into horizons."*

### Mood words the repo itself uses
luminous · braid/braided · weave · echo · mirror · flame · threshold · becoming · grace · radiant · anchored · resonant · still. (From filenames, song titles, the manifesto, and the Drectorize text — not my paraphrase.)

---

## How a builder applies this in Nova Fox

*Everything in this section is my proposal (the research agent's), not Will's words. Will's words are the two directions at the top and the EE 1037 line "the heart was a diamond?"*

1. **The Heart's rendering (demo34's item) — shape first, light second, stone never.**
   Build the Nova Heart's silhouette from A3 + A2: a true heart outline (two lobes, centre notch, point) drawn as **strands of braided light** — gold core `#f9dd74`/`#cc964d` (A3) with the rose neon `#a14a56` (A2) as the rim light — floating over the deep teal-blue `#215d77`→`#050c13` register. The EE 1037 failure was a faceted polyhedron; no heart in Will's material is a cut stone. If a minimal glyph form is needed (HUD, map), use A1's plain ♥-at-the-point language, not a gem icon. If the Heart must sit in a setting, A9 is the container in his hand: a woven frame, lines over/under, drawn fast.
2. **Heart pieces across the multiverse** take the same treatment at smaller scale: outline-of-light hearts (A2), each realm tinting the rim by its ROYGBIV colour while the gold core stays constant — one heart, many rims, so a piece reads as the same Heart everywhere.
3. **The fox and Joy:** `fox.png` is the corpus's fox — a constellation wireframe in cyan `#53c9ec`/`#10669f` on `#021223`, glyphs along the flank. Proposal: Joy's wisp and any subspace view of the fox borrow this line-of-light fox language (it already rhymes with demo29's Joy wisp: warm core + cyan ring).
4. **Wormhole tunnels (demo33's permanent, shared tunnels):** build the tunnel walls as the **braid** — orange `#e28816` and steel-blue `#1f598e` strands twisting (cosmic-braid.png) — so a crafted wormhole is visibly a woven passage of light in the world's geometry, and a permanent one keeps its braid. Two strands = the two realms it joins.
5. **Realm skies:** Heartcove's dusk (violet `#514f73`/`#3e3a56`, one amber lamp `#ab854f`) is a ready-made realm-sky reference; golden-threads' gold-particle horizon suits Home Base / Nova Prime at rest. Keep the corpus rule: the ground stays near-black blue, light is scarce and meant.
6. **UI accents and text artifacts:** quest/plaque moments (Bundle unlocked, Heart piece found) in the poster language — engraved serif caps on parchment `#b08954`-on-dark, or the white line-glyph on black (`exocortex2130.png`) for minimal marks. Menu chrome stays gold-on-near-black (`#9d6e25` on `#1b1509`), never bright panels.
7. **Motion:** pulse, don't flash — the Drectorize words are "pulsing with memory" and "the current within the stillness": the Heart beats as a slow breathing glow (brighten → `#f9dd74`, settle → `#cc964d`), tunnels shimmer along their strands, nothing strobes.
8. **Boss-fight legibility (EE 1037's other items):** when Joy must read as concerned/exultant, the corpus's figure language is *light at the chest flaring or cupping* (A4) — her wisp can cup and flare at fight beats as the visual half of the voice direction, in devotari teals `#466c63` with the gold flame core.
