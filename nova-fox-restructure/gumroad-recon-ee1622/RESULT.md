# Gumroad-on-deploy — Recon Report (Worker B, Leg 3 recon)

- **EE at start:** 1622 (EE = floor((unix − 1795327200)/420)+1; measured at 2026-11-29 21:12 CST / 2026-11-30 03:12 UTC)
- **Scope honoured:** recon + `--dry-run` ONLY. No deploy, promote, attach, publish, or unpublish was performed. Post-recon re-check confirms: `published: false`, `builds: []`, sales 0, exactly one file attached (unchanged).
- **CLI:** `gumroad version 2026.11.17` (`~/.local/bin/gumroad`)
- **Auth:** `gumroad auth status --json` → `authenticated: true`, user William Bickford, source `config`.
- **Product:** id `FyZ3PzThou8_Xgfzqpz_gw==`, permalink `nova-fox`, short URL `https://phext.gumroad.com/l/nova-fox`, price 799 cents / `$7.99`, `published: false` (DRAFT), `sales_count: 0`, `file_info: { "Size": "4.68 MB" }`.
- The two stale "$6 once" texts (`custom_summary`, and `additional_details` "Price model") were observed read-only and NOT touched, per instructions (dashboard-only, Will's).

---

## 1. Builds on the product — none

```
$ gumroad builds list --product FyZ3PzThou8_Xgfzqpz_gw== --json
{ "success": true, "builds": [] }
```
Plain output: `No builds found.` The product has never had a web build deployed. There is no live build, no build history, nothing to roll back to in build-space.

## 2. Current 4.68 MB download — a rich-content file attachment, NOT a build

`gumroad products view FyZ3PzThou8_Xgfzqpz_gw== --json` exposes `.product.files` with exactly one entry:

| field | value |
|---|---|
| `files[0].id` | `2Zld_gbdHN3sd6LbaJ4oow==` |
| `files[0].name` | `nova-fox.html` |
| `files[0].size` | `4908220` bytes (= the "4.68 MB" in `file_info`) |
| `files[0].filetype` | `html` |
| `files[0].filegroup` | `url` |
| `files[0].stream_only` | `false` |
| `files[0].url` | `https://files.gumroad.com/attachments/5589573350940/d9f86aa70d154dc6855de29bb3af905d/original/index.html?response-content-disposition=attachment&verify=<signed>` |

Attachment mechanism, confirmed two ways:

- `.product.rich_content` is one page (`id`/`page_id` `VU0y56XEoe0Erd1KcLOsWg==`, `updated_at 2026-11-26T21:07:39Z`) whose doc is: `licenseKey` node → `fileEmbed` node (`attrs.id = 2Zld_gbdHN3sd6LbaJ4oow==`, `attrs.uid = 46c18cc6-f965-9bef-3099-fb5e21d5f00f`, `collapsed: false`) → empty `paragraph`. `gumroad products content get` returns the identical structure.
- So the download lives in the **seller attachments / rich-content file-embed** world (the `files upload` + product-content world), in the attachments namespace under seller id `5589573350940` (the path segment in the file URL; matches the authenticated user id). It is **not** a `builds` artifact — §1 shows the builds list is empty.

Note the stored object name in the URL path is `original/index.html` while the display name is `nova-fox.html`.

**Read-back proof (see §5):** fetching that signed URL with `curl` returned exactly 4,908,220 bytes, SHA-256 `9d17326436d8289e46800bfba182488632dbae46edaaaa62ab51a5100cd24d85`, beginning `<!DOCTYPE html>` / `<title>Nova Fox — demo 3</title>`. That hash is the current live download's fingerprint.

## 3. `builds deploy` / `builds promote` — full help findings

### `gumroad builds deploy <dir|zip> --product <id|permalink> [--promote]`
Help text (verbatim substance):

> Upload a web build and record it as a new immutable version of the product's build. `<dir|zip>` is a .zip, or a folder with index.html at its top level (zipped for you; dotfiles and dot-folders are skipped). The folder may itself be a symlink, but links inside it are not followed: deploy fails on one rather than leave the file out. The build is not live until promoted — pass --promote to do both.

- Required: positional `<dir|zip>` and `--product` (missing `--product` → `usage_error / invalid_input: "--product is required"`, exit 1 — verified even under `--dry-run`).
- Only command-specific flags: `--product` (required), `--promote`. Everything else is a global flag (`--dry-run`, `--json`, `--jq`, `--no-input`, `--yes`, etc.).
- **No size limit is stated** in deploy help, in builds help, or in the CLI's embedded skill (`gumroad skill`). See §6 for the only size number found anywhere (multipart part size).
- Deploy result shape (embedded skill): mutation envelope, build at `.result.build` (`.id`, `.number`, `.status`).
- `builds list` result shape (embedded skill): `.builds[]` with `.id`, `.number`, `.status`, `.byte_size`. No other fields are documented.

### `gumroad builds promote <build-id> --product <id|permalink>`
Help text: "Make a deployed build the live one. The previous live build is superseded; promoting an older build rolls back."
Dry-run exposes the actual request:

```json
{ "dry_run": true, "method": "POST",
  "path": "/products/FyZ3PzThou8_Xgfzqpz_gw==/builds/fake-build-id/promote" }
```

### Promote vs. the DRAFT state — NOT documented; treat as unverified
- Nothing in `builds` help, `builds deploy`/`promote` help, or the embedded skill says promote (a) requires the product to be published, or (b) changes the product's `published` state. The builds overview says only: "A deployed build is not live until it is promoted… The live build is attached to the product as its download."
- The promote request is a POST to a builds sub-resource — it is not the product publish endpoint, and no publish side-effect is mentioned anywhere.
- **Therefore: no evidence promote publishes the product, and no evidence it refuses a draft. This cannot be settled by recon — any real first run must be sequenced deploy-without-promote → re-check `published` → promote → re-check `published` and `files[]` (see §7).** Do not let an automated per-ship step be the first thing to discover this.

## 4. Dry-runs performed (all in /tmp, throwaway)

Throwaway artifact: `/tmp/gumroad-recon/index.html` (48 bytes, one-line HTML) and `/tmp/gumroad-recon/recon.zip` (209 bytes; zip SHA-256 `2ef24626a903f65e18434a92cad4aad4feeabe11c9661362599f2a404ff9cbb4`, containing only `index.html`).

### 4a. Builds deploy dry-runs — shallow: an action string and nothing else
```
$ gumroad builds deploy /tmp/gumroad-recon/recon.zip --product FyZ3PzThou8_Xgfzqpz_gw== --dry-run --json
{ "dry_run": true, "action": "deploy /tmp/gumroad-recon/recon.zip to product FyZ3PzThou8_Xgfzqpz_gw==" }

$ gumroad builds deploy /tmp/gumroad-recon/recon.zip --product FyZ3PzThou8_Xgfzqpz_gw== --promote --dry-run --json
{ "dry_run": true, "action": "deploy /tmp/gumroad-recon/recon.zip to product FyZ3PzThou8_Xgfzqpz_gw== and promote it" }

$ gumroad builds deploy /tmp/gumroad-recon --product FyZ3PzThou8_Xgfzqpz_gw== --dry-run --json   (directory form)
{ "dry_run": true, "action": "deploy /tmp/gumroad-recon to product FyZ3PzThou8_Xgfzqpz_gw==" }
```
No size, no part plan, no request body, and **no content validation**: dry-running a directory with NO `index.html` (`/tmp/gumroad-recon/emptydir/`, containing only `readme.txt`) also returned success. A nonexistent path is the only local check that fires under dry-run (`internal_error: could not stat …: no such file or directory`, exit 1). Consequence: `--dry-run` for builds proves only argument parsing — it cannot pre-flight a real deploy.

### 4b. `files upload` dry-runs — detailed
```
$ gumroad files upload /tmp/gumroad-recon/recon.zip --dry-run --json
{ "dry_run": true, "action": "upload", "path": "/tmp/gumroad-recon/recon.zip",
  "filename": "recon.zip", "size": 209, "part_size": 104857600, "part_count": 1 }

$ gumroad files upload /tmp/gumroad-recon/index.html --name "nova-fox.html" --dry-run --json
{ "dry_run": true, "action": "upload", "path": "/tmp/gumroad-recon/index.html",
  "filename": "nova-fox.html", "size": 48, "part_size": 104857600, "part_count": 1 }
```
`files upload` alone only places a file in the seller attachments namespace and returns `.file_url`; it does **not** attach anything to a product by itself.

### 4c. The attach path that matches the current mechanism — `products update --file` — APPENDS, it does not replace
```
$ gumroad products update FyZ3PzThou8_Xgfzqpz_gw== --file /tmp/gumroad-recon/index.html --file-name "nova-fox.html" --dry-run --json
```
Dry-run result (decisive parts):
- `"preserved": [ { "id": "2Zld_gbdHN3sd6LbaJ4oow==", "name": "nova-fox.html" } ]`, `"removed": []`
- Request: `PUT /products/FyZ3PzThou8_Xgfzqpz_gw==` with `body.files` = [ old file id, new upload (`display_name: "nova-fox.html"`, `external_id: "cli-upload-…"`, `url: "<uploaded:file:0>"`) ]
- `body.rich_content` = the existing page with **both** fileEmbed nodes: the old embed (id `2Zld_…`, uid `46c18cc6-…`) **and** a new embed for the upload.

The flag's own help says it plainly: `--file` = "Add a local file to product content **without replacing existing embeds** (repeatable)". `products content upload` has the same semantics ("A page id that already exists keeps its content and gets the files appended").

**Conclusion for §4's question:** the mechanism that matches how the current download is attached is the **files / rich-content file-embed mechanism** (not builds). But there is **no single CLI command that replaces** the attached file. A replacement in this mechanism is necessarily two writes: (1) add the new file (`products update --file …`), then (2) a whole-document `products content set …` whose page contains only the new fileEmbed and whose product `files` list drops the old id — `content set` is documented as a whole-document write ("Existing pages omitted from the JSON are deleted", confirmation-gated, `--yes` required when removals are intended). That two-step sequence was **not** executed or dry-run-crafted in this recon leg; it must be dry-run-proven before any real run.

## 5. Verification feasibility — byte-identity read-back

### What the API/CLI exposes
- **Product (file mechanism) — full byte-identity IS verifiable, proven in this recon:** `products view --json` → `.product.files[0].size` (exact byte count) and `.product.files[0].url` (signed download URL). Fetch the URL promptly and SHA-256 the body; compare size + hash against the staged artifact.
  - Proven: fetched 4,908,220 bytes via `curl`, size matched `files[0].size` exactly, SHA-256 `9d17326436d8289e46800bfba182488632dbae46edaaaa62ab51a5100cd24d85`.
  - Caveat 1 — the signed URL is short-lived: the `verify=` parameter's timestamp was ~570 s ahead of fetch time (≈10-minute window). A verify step must call `products view` fresh and fetch immediately; a stored URL goes stale.
  - Caveat 2 — in this VM's environment, Python `urllib` got an `IncompleteRead` (696,320 of 4,908,220 bytes) on this URL while `curl -sL` delivered the complete file. Verification scripts here should use `curl` (with `--retry`) and assert the byte count before trusting the hash.
- **Builds — byte-identity is NOT directly verifiable:** `builds list` documents only `.id`, `.number`, `.status`, `.byte_size`. No checksum/hash field exists anywhere in the builds surface (searched help + embedded skill: no `checksum`/`hash` for builds), and builds list exposes no download URL. `.byte_size` gives a size check only — and for a directory deploy the CLI zips for you, so even the size is of a CLI-constructed zip, not of a staged artifact you hashed. Deploying a pre-made zip keeps the uploaded object well-defined, but the API still returns no hash of it.
  - Indirect build verification: after promote, re-read `products view` — if the live build appears in `.product.files[]` with a fetchable signed URL, the §5 product procedure applies to whatever bytes Gumroad serves. Whether promote rewrites `files[]`/rich-content that way is unverified (§3, §7).

## 6. Failure modes & automation risks

1. **Builds dry-run validates almost nothing** (§4a): missing `index.html`, wrong layout, and content problems are invisible until a real deploy. An automated step cannot pre-flight with `--dry-run` alone; it must self-check the artifact (zip listing contains a top-level regular `index.html`; no symlinks inside a directory deploy — deploy "fails on one rather than leave the file out"; dotfiles/dot-folders are silently skipped in directory deploys, so a build that depends on a dotfile will deploy incomplete without an error at dry-run time).
2. **Re-deploy of identical content:** no deduplication is documented anywhere. Builds are "immutable" and each deploy "records it as a new immutable build" / "a new version" — the expected behaviour is a fresh build number every run, with the old builds retained (promoting an older one is the documented rollback). Safe but accreting; an automated per-ship step should expect build-list growth and key its records on build `.number`/`.id`, never on "latest content hash" (there is none).
3. **Append-not-replace trap (file mechanism):** the naive per-ship command (`products update --file …`) leaves customers with BOTH the old and new files embedded (§4c) and grows the rich-content page every ship. This is the single easiest way to silently corrupt the product with an automated step.
4. **Multipart upload ambiguity (files mechanism):** uploads are multipart with `part_size` 104,857,600 (100 MiB); the current 4.9 MB artifact is 1 part. On a `complete_state_unknown` failure, the CLI returns `.error.recovery` fields: finalise with `gumroad files complete --recovery …` or reclaim with `gumroad files abort --upload-id … --key …`. Do NOT blindly re-upload — `files complete` help warns a blind re-finalize "can duplicate the attachment". An automated step must branch on the error code and preserve the recovery object.
5. **Auth expiry signals:** current state is healthy (`auth status`: authenticated, source `config`). The embedded skill's rule: "If a command fails with a seller auth error, run `gumroad auth status --json --no-input` first." Recovery is `gumroad auth login --no-input` (prints an approval URL for a human) or a token via `GUMROAD_ACCESS_TOKEN` / `auth login --with-token` — i.e. **auth recovery is not fully automatable; it needs Will/a human at the approval step.** A second documented auth failure class is scope-based 403s ("Access denied: This endpoint requires the … scope… Run `gumroad auth login` again") for tokens minted before the CLI requested newer scopes; this is documented for media/pages/profile scopes — whether builds/files carry their own scope requirement is not stated.
6. **Rate limits (documented, not a practical risk at per-ship volume):** API 500 requests / 10 s / token; gumroad.com 6,000 requests / hour / IP. One deploy + promote + verify is a handful of requests.
7. **Size limits:** no maximum build/product-file size is stated in any help text or the embedded skill. The only concrete number is the 100 MiB multipart part size, which implies multi-part (i.e. >100 MiB) uploads are supported by design. Current artifact ≈4.9 MB is far inside any plausible bound — but "no stated limit" is itself the finding; do not quote a limit to Will that the CLI never gave.
8. **Delivery-shape risk (builds):** a build is a *hosted playable* artifact — `builds init` help notes the Gumroad player serves a build "from a sandboxed frame whose content security policy blocks CDN scripts". Nova Fox's current promise (product description / additional details) is a **downloadable single-file build** ("Download Nova Fox", "download it once and it plays anywhere, offline"). The builds overview says the live build "is attached to the product as its download", but whether a promoted build still delivers a saveable single file to buyers — or converts delivery into hosted-player access — is not answered by any CLI text. Switching mechanisms is therefore not a pure implementation detail; it may change what buyers receive.

## 7. Exact commands a real per-ship update would run

### Option A — builds mechanism (new mechanism; does not match current attachment)
```sh
# Stage a deterministic zip whose top level is index.html (+ assets), hash it first:
sha256sum <staged>.zip ; unzip -l <staged>.zip   # assert top-level index.html, no symlinks

# Step 1 — deploy WITHOUT promote (keeps the current download untouched):
gumroad builds deploy <staged>.zip --product FyZ3PzThou8_Xgfzqpz_gw== --json --no-input
#   → read .result.build.id / .number / .status

# Step 2 — gate: confirm the product is still a draft and unchanged:
gumroad products view FyZ3PzThou8_Xgfzqpz_gw== --json --no-input \
  --jq '{published:.product.published, files:.product.files}'
gumroad builds list --product FyZ3PzThou8_Xgfzqpz_gw== --json --no-input
#   → compare .builds[] byte_size against the staged zip size (only check available)

# Step 3 — promote (only after Step 2 passes, first time under human/Coordinator eye):
gumroad builds promote <build-id> --product FyZ3PzThou8_Xgfzqpz_gw== --json --no-input
#   (equivalent one-shot for later, proven runs: add --promote to Step 1)

# Step 4 — re-verify: published must still be false; inspect what files[] now shows;
#         if files[0].url is present, fetch it with curl immediately and sha256 it.
```
Draft-state consequence: deploy alone — none documented, build sits unpromoted and not live. Promote — makes the build the product's live download, superseding the previous live download; **effect on `published` is undocumented (§3)** and must be observed at Step 4 on the first real run. Rollback: `gumroad builds promote <older-build-id> --product …`.

### Option B — file mechanism (matches current attachment; replacement is two writes)
```sh
# Step 1 — add the new file (APPENDS; product temporarily has old + new embeds):
gumroad products update FyZ3PzThou8_Xgfzqpz_gw== \
  --file <staged-nova-fox.html> --file-name "nova-fox.html" --json --no-input

# Step 2 — replace the rich content so only the new file remains:
#   craft content.json from `gumroad products content get …` with the fileEmbed
#   (and the product files list) referencing ONLY the new file id, then:
gumroad products content set FyZ3PzThou8_Xgfzqpz_gw== content.json --dry-run --json --no-input
gumroad products content set FyZ3PzThou8_Xgfzqpz_gw== content.json --yes --json --no-input

# Step 3 — verify byte-identity (proven procedure, §5):
gumroad products view FyZ3PzThou8_Xgfzqpz_gw== --json --no-input   # fresh signed URL
curl -sL "<files[0].url from the fresh view>" -o /tmp/verify.html
sha256sum /tmp/verify.html   # must equal sha256 of the staged file; size must equal files[0].size
```
Draft-state consequence: neither command is a publish verb; nothing in their help suggests they change `published`. Step 2 is the dangerous write (whole-document replace; omitted pages are deleted) — its dry-run must be eyeballed before the real run, and this exact sequence still needs a dry-run-crafted proof in the next leg.

## 8. Hard stops / open questions for Coordinator C

1. **No hard stop on recon itself** — every recon task completed; product left exactly as found (draft, 0 builds, 1 file, 0 sales).
2. **Decision needed before any real deploy — mechanism choice is a product decision, not an implementation detail:** the current download is a rich-content file attachment; `builds` is a different delivery system (hosted playable build, sandboxed player) that has never been used on this product, whose interplay with the existing fileEmbed (replace? coexist? convert?) and whose effect on the draft flag are both **undocumented and untestable under recon limits**. First real run of either option must be treated as a supervised experiment with before/after `products view` snapshots, not as the debut of an unattended per-ship automation.
3. **No hash read-back for builds** — if Will's per-ship requirement includes byte-identity proof, the builds path cannot provide it from its own API surface (size only); only the file path (§5) or a post-promote `files[]` URL fetch can.
4. **No stated size limit** for builds/product files anywhere in the CLI surface (§6.7).
