#!/bin/bash
# s2b-recon8.sh — cdp_test3.mjs launch/resolver defaults.
set -u
D=~/nf-env/areas/s2bgate/engine/integration
grep -n 'host-resolver\|NF_URL\|NF_PORT\|127\.0\.0\.' "$D/cdp_test3.mjs" | head -20
grep -n 'host-resolver\|127\.0\.0\.' "$D/lite_e2e.mjs" "$D/menu_e2e.mjs" 2>/dev/null | head
