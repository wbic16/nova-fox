#!/bin/bash
# Read the demo34 job configs (builders identity; token never printed).
set -e
CREDS=$(sudo cat /root/ldap-credentials.txt)
U=$(echo "$CREDS" | grep -o 'builders[^ ]*' | head -1 || true)
# credentials file shape is unknown here; try common extractions
USERPASS=$(echo "$CREDS" | grep -i 'builders' | head -1 | sed 's/.*builders[^:]*: *//')
echo "creds lines: $(echo "$CREDS" | wc -l)"
echo "$CREDS" | sed 's/:[^ ]*/: <redacted>/' | head -8
