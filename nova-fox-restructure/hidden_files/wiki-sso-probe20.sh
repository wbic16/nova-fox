#!/bin/bash
# reader_page tail: body construction + format! call shape.
set -u
F=~/phext-lattice-reader/src/bin/phext_edit.rs
sed -n '1480,1542p' "$F"
