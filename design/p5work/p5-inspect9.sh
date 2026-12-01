#!/bin/bash
grep -rl "builders" /tmp/*.sh ~/nf-env/areas/p2dig/*.sh ~/nf-env/areas/demo43/*.sh 2>/dev/null | head
echo ---TMP-RECENT---
ls -t /tmp/*.sh 2>/dev/null | head -15
echo ---SEARCH-TOKEN-USE---
grep -rl "ldap-credentials" /tmp/*.sh ~/nf-env/areas/*/  --include="*.sh" 2>/dev/null | head -6
