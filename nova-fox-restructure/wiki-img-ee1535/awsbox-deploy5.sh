#!/bin/bash
# Runs ON awsbox: verify staged files, swap the book, sync src/, restart the wiki service.
set -eu
cd ~/nova-fox-wiki
echo "== staged file hashes =="
sha256sum data/wiki.phext.new-ee1535 src/nova-fox-front.webp src/build-wiki.py.new-ee1535
[ "$(sha256sum data/wiki.phext.new-ee1535 | cut -d' ' -f1)" = "96fbc827122e2fdd1b6ddde74b47c4cdb391b0d4e6c69cb8a516ca796b91970c" ] || { echo "BOOK HASH DRIFT"; exit 1; }
[ "$(sha256sum src/nova-fox-front.webp | cut -d' ' -f1)" = "0dcf440d4684554b9bc87c0bef2e383d39e02e41e351d76c19023cf853f08cbb" ] || { echo "WEBP HASH DRIFT"; exit 1; }
echo "== current book (before) =="
sha256sum data/wiki.phext
systemctl --user stop nova-fox-wiki.service
cp -a data/wiki.phext data/wiki.phext.bak-ee1535
mv data/wiki.phext.new-ee1535 data/wiki.phext
mv src/build-wiki.py.new-ee1535 src/build-wiki.py
rm -f src/nova-fox-heart.jpg
systemctl --user start nova-fox-wiki.service
sleep 2
systemctl --user is-active nova-fox-wiki.service
echo "== after =="
ls -la data/ src/
sha256sum data/wiki.phext
