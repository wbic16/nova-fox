#!/bin/bash
# Runs ON the hub: push new book + assets to awsbox staging names.
set -eu
scp -o BatchMode=yes -o ConnectTimeout=20 ~/wiki-new-ee1535.phext wbic16@100.78.221.38:/home/wbic16/nova-fox-wiki/data/wiki.phext.new-ee1535
scp -o BatchMode=yes -o ConnectTimeout=20 ~/wikibox-repo/nova-fox/nova-fox-front.webp wbic16@100.78.221.38:/home/wbic16/nova-fox-wiki/src/nova-fox-front.webp
scp -o BatchMode=yes -o ConnectTimeout=20 ~/wikibox-repo/nova-fox/build-wiki.py wbic16@100.78.221.38:/home/wbic16/nova-fox-wiki/src/build-wiki.py.new-ee1535
echo PUSHED
