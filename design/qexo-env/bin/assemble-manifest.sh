#!/bin/bash
# assemble-manifest — compute the Nova Fox builder-environment status from leg
# evidence in ~/nf-env/registry and write the manifest ~/nf-env/ENVIRONMENT.md.
# GREEN is computed from evidence, never asserted. Exit 0 iff GREEN.
set -u
ENV_DIR="$HOME/nf-env"
REG="$ENV_DIR/registry"
EE=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))
NOW=$(date -Is)
fails=""

sync_ok=0; sync_line="no evidence"
if [ -f "$REG/sync-status.txt" ]; then
  frc=$(grep -E '^fetch_rc:' "$REG/sync-status.txt" | awk '{print $2}')
  verd=$(grep -E '^verdict:' "$REG/sync-status.txt" | awk '{print $2}')
  sync_line=$(grep -E '^(head|origin_exo|behind|verdict):' "$REG/sync-status.txt" | tr '\n' ' ')
  if [ "$frc" = "0" ]; then
    case "$verd" in SYNCED|FF-UPDATED|REPORT-ONLY) sync_ok=1 ;; esac
  fi
  [ $sync_ok = 0 ] && fails="$fails sync(fetch_rc=$frc verdict=$verd)"
else
  fails="$fails sync(no-status-file)"
fi

unit_ok=0; unit_line="no evidence"
if [ -f "$REG/unit-verify1.result" ]; then
  uexit=$(grep -E '^exit:' "$REG/unit-verify1.result" | awk -F: '{print $2}')
  unit_line=$(cat "$REG/unit-verify1.result" | tr '\n' ' ')
  [ "$uexit" = "0" ] && unit_ok=1 || fails="$fails unit(exit=$uexit)"
else
  fails="$fails unit(no-result)"
fi

jen_ok=0; jen_line="no evidence"
if [ -f "$REG/jenkins-verify.result" ]; then
  jres=$(grep -E '^result:' "$REG/jenkins-verify.result" | awk '{print $2}')
  jen_line=$(cat "$REG/jenkins-verify.result" | tr '\n' ' ')
  [ "$jres" = "SUCCESS" ] && jen_ok=1 || fails="$fails jenkins(result=$jres)"
else
  fails="$fails jenkins(no-result)"
fi

stg_ok=0; stg_line="no evidence"
if [ -f "$REG/stage-check.log" ]; then
  stg_line=$(grep -E '^(hub sha256|awsbox sha256|verdict):' "$REG/stage-check.log" | tr '\n' ' ')
  grep -q 'STAGE-ROUTE-OK' "$REG/stage-check.log" && stg_ok=1 || fails="$fails staging"
else
  fails="$fails staging(no-log)"
fi

if [ $sync_ok = 1 ] && [ $unit_ok = 1 ] && [ $jen_ok = 1 ] && [ $stg_ok = 1 ]; then
  STATUS="GREEN"
else
  STATUS="RED"
fi

NODE_V=$(node --version 2>/dev/null)
QEXO_V=$(qexo --version 2>/dev/null | head -1)
PORTS=$(cat "$REG/ports.tsv" 2>/dev/null | sed 's/\t/ | /g')

{
  echo "# Nova Fox Builder Environment — Manifest (hub copy)"
  echo
  echo "ENVIRONMENT: $STATUS — EE $EE — $NOW"
  if [ "$STATUS" = "RED" ]; then echo "failed legs:$fails"; fi
  echo
  echo "This manifest is the declared environment for Nova Fox builders on"
  echo "aletheia-core. It was stood up through qexo (stage-1 spool jobs) and its"
  echo "status line is computed from leg evidence by bin/assemble-manifest.sh."
  echo "No builder run starts inside this environment until the status reads GREEN."
  echo
  echo "## Standing authorization"
  echo
  echo "Will (standing, on record): wbic16 clones are auto-approved for building;"
  echo "commits and PRs from Will's own repos are acted on immediately. Builders"
  echo "working in this environment do not re-ask for clone/build approval. The"
  echo "environment itself was directed by Will on 2026-11-26 22:24 CST and its"
  echo "setup dispatched through qexo per his 22:25 CST refinement."
  echo
  echo "## Clone of record"
  echo
  echo "- Repo: wbic16/nova-fox at ~/nf-repo (branch of record: exo; SSH remote only)"
  echo "- Discipline: bin/nf-sync.sh — fetch always; fast-forward only when the"
  echo "  working tree is fully clean; otherwise report-only. In-flight builder"
  echo "  work in this tree is never touched, reset, or rebased by the environment."
  echo "- No per-builder fresh clones. Ever. Isolation happens in areas (below)."
  echo "- Sync evidence: $sync_line"
  echo
  echo "## Builder areas and CDP ports"
  echo
  echo "- bin/nf-area.sh create <name> exports origin/exo into ~/nf-env/areas/<name>"
  echo "  (git archive; read-only on the clone of record) and registers a private"
  echo "  CDP port. Port scheme: env range starts at 9411, +1 per area, recorded in"
  echo "  registry/ports.tsv. Legacy estate allocations 9381 and 9393 (dev-loop and"
  echo "  demo trees) are outside this range and are not reused."
  echo "- Registered areas (name | port | commit | created):"
  if [ -n "$PORTS" ]; then echo "$PORTS" | sed 's/^/  /'; else echo "  (none)"; fi
  echo
  echo "## Unit suite"
  echo
  echo "- bin/nf-unit.sh <area> [subpath] runs test3.mjs in the area (default"
  echo "  subpath engine/integration); the script's exit code is the suite's."
  echo "- Evidence (area verify1): $unit_line"
  echo
  echo "## Jenkins"
  echo
  echo "- Template job: nova-fox-e2e-template (params TREE, COMMIT, MODE=full|smoke),"
  echo "  disk-installed at /var/lib/jenkins/jobs/nova-fox-e2e-template."
  echo "- Invocation while the REST trigger is down (LDAP realm has no admin user;"
  echo "  token auth 500s): bin/nf-jenkins.sh run <TREE> [MODE] [COMMIT] copies the"
  echo "  template to a one-shot job with a TimerTrigger ~4 min out and restarts"
  echo "  Jenkins to load it; it refuses to restart while a build is running."
  echo "  bin/nf-jenkins-wait.sh <TREE> collects the result. When the LDAP realm is"
  echo "  fixed (separate task), REST triggering replaces nf-jenkins.sh; the"
  echo "  template job stays. No GitHub Actions, ever."
  echo "- Evidence: $jen_line"
  echo
  echo "## Staging"
  echo
  echo "- bin/nf-stage.sh is the only staging route: hub to awsbox"
  echo "  /home/wbic16/fox-phext-launch/site/index.html, sha256 verified at both"
  echo "  ends (awsbox is reached from the hub; it refuses the hatch VM key)."
  echo "  --check round-trips a probe file and removes it; it ships nothing."
  echo "  Installing from staging into the webroot remains Will's step."
  echo "- Evidence: $stg_line"
  echo
  echo "## Toolchain (hub, at manifest time)"
  echo
  echo "- qexo: $QEXO_V (stage-1 spool: ~/qexo-dispatch, dispatchd + qexo-dispatch.py)"
  echo "- node: $NODE_V"
  echo "- e2e browser: Playwright Chromium from ~/.cache/ms-playwright (job-resolved)"
  echo "- git remote: SSH (git@github.com) only; fetch+rebase before any push;"
  echo "  never force-push; ls-remote verify after push."
  echo
  echo "## GREEN definition"
  echo
  echo "GREEN requires one full verification cycle, all four legs evidenced:"
  echo "1. sync check ran with fetch_rc 0 and an honest verdict;"
  echo "2. unit suite exit 0 inside a fresh isolated area;"
  echo "3. one template-job Jenkins run finished SUCCESS;"
  echo "4. staging dry check round-tripped with matching sha256."
  echo "Any missing or failed leg makes the status RED and names the leg."
  echo
  echo "## Deferred (recorded, not silently dropped)"
  echo
  echo "- In-repo copy of this manifest (docs/ENVIRONMENT.md in wbic16/nova-fox):"
  echo "  deferred while demo28/demo29/demo30 builds are in flight, so exo does not"
  echo "  move under them from this setup. Follow-up, once they land: in a clean"
  echo "  nf-area, copy ~/nf-env/ENVIRONMENT.md to docs/ENVIRONMENT.md, commit on"
  echo "  exo, push (fetch+rebase first, never force), ls-remote verify."
} > "$ENV_DIR/ENVIRONMENT.md"

echo "ENVIRONMENT STATUS: $STATUS (EE $EE)$fails"
[ "$STATUS" = "GREEN" ]
