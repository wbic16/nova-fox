#!/usr/bin/env python3
"""Nova Fox F1 step 5 consumer build (redesign/consumer-build.py, EE 5791).

The ONE real consumer of the F1 cutover (step 5 of the EE 5739 brief,
consumer form (A) ruled by Lumora, QC lead, EE 5791): the demo page
shell builds/demo369/page3.html with its /*__BUILT_MODULE__*/ token
replaced directly by the pinned assembler's whole file
(nova-fox-assembled.js, produced by redesign/assemble.py from
nova-fox.phext at the current tree). No build3.py: the consumer loads
the phext-derived assembled build itself, not the monolith builder's
output. Every other page shell and the shipped game are untouched;
the public flip of fox.phext.io is NOT part of F1 step 5.

Usage: python3 redesign/consumer-build.py [repo_root] [outdir]
  repo_root defaults to the parent of this script's directory;
  outdir defaults to <repo_root>/redesign/dist/consumer.
Writes index.html (the consumer page) and consumer-report.json into
outdir. Exit 1 if the shell token is missing, if the assembled module
contains a </script sequence (it could not ride inside the shell's
module script element), or if the assembler fails.

Named assembly gaps (Lumora condition 2, EE 5791): the assembled file
does NOT carry build3.py's Penny-font embed
(the shell's /*__PENNY_FONT_WOFF2__*/ token is
left exactly as the shell carries it). Those gaps are recorded in
consumer-report.json, not patched here: any fix lands in
redesign/assemble.py as emission rules, never as hand-edits to this
consumer page and never via build3.py. Step 6 (played check + Jenkins
e2e) judges this consumer in the medium; a parse pass is not a play
pass.
"""
import hashlib
import json
import pathlib
import subprocess
import sys
import tempfile

_here = pathlib.Path(__file__).resolve()
root = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else _here.parent.parent
outdir = pathlib.Path(sys.argv[2]) if len(sys.argv) > 2 else root / "redesign" / "dist" / "consumer"

TOKEN = "/*__BUILT_MODULE__*/"
shell_path = root / "builds" / "demo369" / "page3.html"
shell = shell_path.read_text(encoding="utf-8")
if shell.count(TOKEN) != 1:
    print(f"FAIL consumer build: shell carries {shell.count(TOKEN)} module tokens, expected exactly 1")
    sys.exit(1)

with tempfile.TemporaryDirectory() as tmp:
    asm = subprocess.run(
        [sys.executable, str(root / "redesign" / "assemble.py"), str(root), tmp],
        capture_output=True, text=True,
    )
    if asm.returncode != 0:
        print("FAIL consumer build: assemble.py failed")
        print(asm.stdout[-2000:])
        print(asm.stderr[-2000:])
        sys.exit(1)
    assembled_path = pathlib.Path(tmp) / "nova-fox-assembled.js"
    assembled = assembled_path.read_text(encoding="utf-8")
    report = json.loads((pathlib.Path(tmp) / "assemble-report.json").read_text(encoding="utf-8"))

if "</script" in assembled.lower():
    print("FAIL consumer build: assembled module contains a </script sequence")
    sys.exit(1)

page = shell.replace(TOKEN, assembled)
outdir.mkdir(parents=True, exist_ok=True)
(outdir / "index.html").write_text(page, encoding="utf-8")
consumer_report = {
    "consumer": "builds/demo369/page3.html shell, /*__BUILT_MODULE__*/ <- nova-fox-assembled.js",
    "form": "A (Lumora ruling, EE 5791)",
    "assembled_sha256": hashlib.sha256(assembled.encode("utf-8")).hexdigest(),
    "assembled_chars": len(assembled),
    "page_chars": len(page),
    "page_sha256": hashlib.sha256(page.encode("utf-8")).hexdigest(),
    "assembly_gaps_named": [
        "Penny-font embed absent: shell /*__PENNY_FONT_WOFF2__*/ token left as carried",
    ],
    "assembly_emissions": [
        "Narration audio embed: narration-data.js emitted by redesign/assemble.py from audio/narration-audio-joy via build3.py's fail-closed bake (NARRATION_AUDIO + NARRATION_MANIFEST), placed immediately after the WASM embed in build3.py part order (EE 6056 emission rule; Jenkins build #63 narration cluster)",
        "Part table fill: redesign/assemble.py performs build3.py's NF-PART-TABLE-WRITE on the assembled game3.js — PART_NAMES parsed fail-closed from build3.py's NF-PART-TABLE block, the /*__NF_PART_TABLE__*/null mark filled exactly once (EE 6296 emission rule; Row 14 M14-C, realized EE 6295)",
        "WASM core embed: nova_core_b64.js emitted by redesign/assemble.py immediately before game3.js (EE 5899 emission rule; played-check finding EE 5898)",
        "Load order: the whole file rides in build3.py's part order under redesign/assemble.py's EE 5899 rule (played-check findings EE 5898-5899: WASM const, kernels TDZ, DIAL_LS_KEY TDZ)",
        "three.js namespace: three-namespace.js emitted by redesign/assemble.py from assets/three.module.js via build3.py's export-block transform, placed first in the whole file (EE 5899 emission rule; named gap 1, EE 5889; played-check finding EE 5899: THREE not defined)",
        "Ship log data: shiplog-data.js emitted by redesign/assemble.py from SHIPLOG.md via build3.py's fail-closed bake, placed immediately before shiplog.js (EE 5899 emission rule; played-check finding EE 5899: SHIP_LOG not defined)",
    ],
    "assemble_report_files": sorted(report.keys()) if isinstance(report, dict) else report,
}
(outdir / "consumer-report.json").write_text(json.dumps(consumer_report, indent=2) + "\n", encoding="utf-8")
print(f"consumer page: {len(page)} chars sha256 {consumer_report['page_sha256']}")
print(f"assembled module: {len(assembled)} chars sha256 {consumer_report['assembled_sha256']}")
print("assembly gaps named: " + "; ".join(consumer_report["assembly_gaps_named"]))
