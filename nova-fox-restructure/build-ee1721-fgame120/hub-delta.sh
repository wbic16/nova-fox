#!/bin/bash
set -u
diff -rq ~/nf-ship-ee1717/builds/demo164 ~/nf-build-ee1721/builds/demo165 2>/dev/null | grep -v "/assets/" || true
echo "== assets-only diff count =="
diff -rq ~/nf-ship-ee1717/builds/demo164 ~/nf-build-ee1721/builds/demo165 2>/dev/null | grep -c "/assets/" || true
