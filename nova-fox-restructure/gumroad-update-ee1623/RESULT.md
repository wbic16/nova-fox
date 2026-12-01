# Gumroad per-ship update — PROVEN AND EXECUTED (Worker C, Leg 3 execution)

- **EE:** 1623 (start and finish; EE = floor((unix − 1795327200)/420)+1)
- **Verdict: SUCCESS.** The EE 1621 staged build is now the Gumroad download for product `FyZ3PzThou8_Xgfzqpz_gw==` (permalink `nova-fox`). Byte-identity verified end-to-end. Product remains **DRAFT** (`published: false` before and after), price 799 ($7.99), sales 0.
- **CLI:** `gumroad` at `~/.local/bin/gumroad`, auth healthy (William Bickford, source `config`).

## The artifact

- Staged "full" build = hub `~/nf-ship-ee1621/builds/demo135/index.html` (the file staged to awsbox `~/fox-phext-launch/site/nova-fox-full.html`), identified from the consumer ship record (`consumer-ee1618-f92-97/RESULT.md` §4–5). Single-file HTML, same nature as the current Gumroad file. No ambiguity: the only other candidate, `lite.html` (10,870 bytes), is the lite build, not "full".
- Fetched hub → local `nova-fox.html` in this evidence dir: **6,500,288 bytes, sha256 `4bbd621c6f0ed99d4e9b899da25730b31be1358730229513711fe4e2a9db8fa3`** — matches the ship record exactly (hub hash == local hash == recorded hash). See `artifact-hash.txt`.

## What was replaced

| | file id | size | sha256 |
|---|---|---|---|
| Old download | `2Zld_gbdHN3sd6LbaJ4oow==` | 4,908,220 | `9d17326436d8289e46800bfba182488632dbae46edaaaa62ab51a5100cd24d85` |
| New download | `aTGDAsKYMGHE_5nJtHGezw==` | 6,500,288 | `4bbd621c6f0ed99d4e9b899da25730b31be1358730229513711fe4e2a9db8fa3` |

## Sequence executed (all outputs in this dir)

1. **Snapshot (rollback record):** `products view --json` → `pre-state.json`; `products content get --json` → `pre-content.json`. Confirmed `published: false`, price 799, one file, content = [licenseKey, fileEmbed(old), paragraph] on page `VU0y56XEoe0Erd1KcLOsWg==`.
2. **Append-upload:** `products update <id> --file ./nova-fox.html --file-name "nova-fox.html"` — dry-run first (`update-dryrun.json`, confirmed append semantics), then real (`update-result.json`). New file id `aTGDAsKYMGHE_5nJtHGezw==`. No `complete_state_unknown`; no recovery path needed. Product still draft after this step (`mid-state.json`).
3. **Build replacement document:** took the post-append content (`mid-content.json`, [licenseKey, fileEmbed(old), fileEmbed(new), paragraph]) and removed ONLY the old fileEmbed node → `new-content.json` = [licenseKey, fileEmbed(new, uid `49c95f70-c715-4e48-bbc8-a6cfcafc637d`), paragraph]. Programmatic check: all non-embed nodes/structure identical to pre-state.
4. **Dry-run the swap:** `products content set <id> new-content.json --dry-run --json` (`content-set-dryrun.json`) — request body contains ONLY `rich_content` with exactly one fileEmbed (new id), licenseKey intact, same page id. No other product fields in the body.
5. **Execute:** `products content set <id> new-content.json --yes --json --no-input` → success, "Product content updated." (`content-set-result.json`).
6. **Verify:** fresh `products view` (`post-state.json`) + `products content get` (`post-content.json`): content references ONLY the new file; fetched the new file's fresh signed URL with `curl` immediately → `downloaded-verify.html`, **6,500,288 bytes, sha256 `4bbd621c…a3` == staged artifact hash. PASS.** `custom_summary`, `additional_details` (incl. the stale "$6 once" texts), `description`, and `name` are byte-identical pre vs post (programmatic equality check). `published: false`, price 799, sales 0.

## Honest orphan note

The old file `2Zld_gbdHN3sd6LbaJ4oow==` **remains in the product's `files[]` list** after the content swap, but it is referenced by **no** content node — the download buyers receive is the file the rich content references, i.e. the new file only (proven by the post-state content + the signed-URL fetch of the referenced file). The `content set` API surface used here does not prune `files[]`. Each future ship will leave one more orphan entry in `files[]`; harmless for delivery, worth a periodic cleanup if a file-removal verb is ever identified. (Not attempted here: out of the authorised sequence.)

## Repeatable per-ship sequence (automation spec)

For each future consumer ship, with the new staged single-file build at `<staged.html>` and its recorded sha256 `<SHA>`:

```sh
PID='FyZ3PzThou8_Xgfzqpz_gw=='; G=gumroad
# 0. Gate: artifact hash must equal the ship record; product must be a draft.
sha256sum <staged.html>                      # == <SHA> or STOP
$G products view $PID --json --no-input > pre-state.json    # assert .product.published == false; save as rollback record
$G products content get $PID --json --no-input > pre-content.json
# 1. Append-upload the new file (this APPENDS by design; step 2 fixes the content).
cp <staged.html> ./nova-fox.html
$G products update $PID --file ./nova-fox.html --file-name "nova-fox.html" --json --no-input > update-result.json
#    On complete_state_unknown: use `files complete --recovery …` from the error; NEVER blind re-upload.
#    Read the new file id: the files[] entry whose id was not in pre-state.json.
# 2. Craft new-content.json from a fresh `products content get`: delete every fileEmbed
#    whose attrs.id != <new file id>; change nothing else (licenseKey and all text survive).
$G products content get $PID --json --no-input > mid-content.json   # then edit -> new-content.json
$G products content set $PID new-content.json --dry-run --json --no-input   # eyeball: exactly one fileEmbed (new id), licenseKey present
$G products content set $PID new-content.json --yes --json --no-input
# 3. Verify byte-identity: fresh view, fetch the referenced file's signed URL IMMEDIATELY (~570 s window), curl only.
$G products view $PID --json --no-input > post-state.json
curl -sL --retry 3 "<files[<new id>].url from post-state.json>" -o verify.html
sha256sum verify.html   # MUST equal <SHA>; byte size MUST equal files[<new id>].size
#    Also assert: published == false, price unchanged, custom_summary/additional_details identical to pre-state.json.
```

Key facts for the automation: `products update --file` always appends (never use it alone); true replacement = append + whole-document `content set` referencing only the new fileEmbed; `content set` touches only `rich_content` (the "$6 once" texts live outside it and are untouched); verification must use `curl` (Python urllib truncated this URL in this VM during recon) and a fresh signed URL.
