# Telemetry digest — CANDIDATE flags only

Rollup run at EE 1660 (computed clock) over nova-phox-telemetry.phext: 2 build(s), 18 batch scroll(s). A flag here is a CANDIDATE, never a finding, until replay-verified by a non-producer in the medium.

## Build EE 1648 — 17 scroll(s), 6 session(s), 55 event(s)
Kinds: anomaly=2, collect=3, death=3, perf=4, pos=35, session=6, summary=2

### CAND-TEL-1648-1 — ENTITY-ANOMALY
Evidence: 2 anomaly event(s); first: etype=entity-solid kind=surface id=5 realm=nova at (38.2, 15.6, 26.9), path=16,25;16,22;17,18;18,15;18,12
Status: CANDIDATE — not a finding until replay-verified by a non-producer.

### CAND-TEL-1648-2 — DEATH-CLUSTER
Evidence: 3 deaths in realm=nova grid cell (3, 1) across 3 sessions; spots (38.3, 14, 23.7), (38.3, 14.4, 23.7), (42.2, 15, 23.7); causes unknown
Status: CANDIDATE — not a finding until replay-verified by a non-producer.

### CAND-TEL-1648-3 — FPS-COLLAPSE
Evidence: realm=nova: 4 perf windows, median p50 fps 9.5 (< 30)
Status: CANDIDATE — not a finding until replay-verified by a non-producer.

## Build EE 1657 — 1 scroll(s), 1 session(s), 1 event(s)
Kinds: perf=1

No candidates.
