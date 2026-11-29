# Collectibles registry rebuild — evidence (EE 1339–1340)

Ruling applied (Will, verbatim, EE ~1333): "all proper nouns declared in the data are collectible".
Builder: ~/workspace/nova-fox/backend/import_collectibles_registry_v2.py, run on awsbox
(~/nova-phox/collectibles-import/, SQ 127.0.0.1:18941, key file on-box) at EE 1340.
Full run outputs on awsbox: run1-v2.txt, run2-v2.txt, run3-v2.txt, verify-v2.txt.

## Roster
- roster|609 (was 79): base 79 (design §§1.1–1.4 + EE 1316 ruling) + census additions 9
  (Emily, Fable, Futureshaper, Hermes, Orin 2, Other, Shon-Shadow, Splinter, Tester)
  + people-record 2 (Astra, Joy) + wavefront-region 1 (The Shoals) + points 518 (incl. Orai).
- Per-realm: Nova Prime 58, Ashfall Haven 55, Ni-Knight 55, Logos Prime 55, Elven Path 55,
  Orchid Flow 55, Halycon Vector 55, Delta Wood 55, Best Willow 57, Plain View 55, Trust Fall 54.

## Diff-clean proof
- run1: written=531, unchanged=79, total=610; manifest-sha256 ff179b46a667de00a599f9cf8f7fcdc78ff3cf5998aeb710a8a4b490a704d964 (610 scrolls).
- run2: written=0, unchanged=610; manifest identical.
- run3 (after the gateway probe): written=0, unchanged=610; manifest identical — no pollution.
- verify-only: index 609 entries, records-verified 609, flagged-names-missing none,
  excluded-present none, verify PASS.

## Gateway collect proof (public route https://phext.tech/api/v2/collect, EE 1340)
Synthetic identity: roster-probe-synthetic-ee1340; collection scroll 3.145.8/112.160.162/179.168.49.
- pre-state: 0 bytes, sha256 e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855.
- collect orai → http 200 {"status":"collected","character":"orai","realm":"Best Willow","ee":1340}.
- collect orai again → http 200 {"status":"already-home","ee":1340}; scroll sha256
  32039f5be8f327e6b01c3432d4b553d574ab189a36f7d71541c353991b99af87 before and after replay (byte-identical).
- cleanup: scroll restored to pre-state via SQ update; post-cleanup sha256 = e3b0c442… (empty) — restored.
- probe PASS. Probe script: ~/workspace/nova-fox/backend/ee1339-run/collect_probe.py (run on awsbox).
