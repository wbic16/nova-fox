#!/bin/bash
set -u
for f in /tmp/demo35-ee1041-console.log /tmp/demo35-ee1041b-console.log /tmp/demo35-ee1041c-console.log; do
  echo "===== $f ====="; ls -la $f 2>/dev/null || continue
  sed -n '200,220p' $f
done
