#!/usr/bin/env python3
"""fractal_census.py -- measure whether a fractal / self-similarity
dictionary layer would pay on top of gzip for the minimized Nova Fox
module, or whether gzip's own back-references already capture the
self-similarity more cheaply than any source-level factoring could.

Three measurements on the input bytes:
  1. Aligned-block census: for block sizes 32..256, how many bytes sit
     in exact duplicate aligned blocks (a LOWER bound on redundancy --
     deflate finds unaligned repeats too).
  2. Marker-factor experiment: replace 2nd+ occurrences of aligned
     128-byte blocks with 8-byte markers (an information-content
     measure, not a valid artifact), then gzip. If factored+gz is not
     smaller than plain gz, a source-level dictionary cannot win:
     deflate encodes a repeat for ~2-4 bytes regardless of alignment,
     cheaper than any marker/reference a JS-level scheme can express.
  3. Window sweep: gzip at wbits 15/12/9 shows how much of the
     redundancy lives at long range; lzma is printed as a redundancy
     ceiling reference (not a wire format candidate).

Usage: fractal_census.py <file>
"""

import gzip
import hashlib
import lzma
import sys
import zlib


def gz(data, wbits=31):
    c = zlib.compressobj(9, zlib.DEFLATED, wbits)
    return len(c.compress(data) + c.flush())


def census(data, size):
    seen = {}
    dup_bytes = 0
    for off in range(0, len(data) - size + 1, size):
        h = hashlib.sha256(data[off:off + size]).digest()
        if h in seen:
            dup_bytes += size
        else:
            seen[h] = off
    return dup_bytes


def marker_factor(data, size=128, marker_len=8):
    seen = {}
    out = []
    pos = 0
    idx = 0
    for off in range(0, len(data) - size + 1, size):
        out.append(data[pos:off])
        block = data[off:off + size]
        h = hashlib.sha256(block).digest()
        if h in seen:
            out.append(b"\x00FR%05d" % (seen[h] % 100000))
        else:
            seen[h] = idx
            idx += 1
            out.append(block)
        pos = off + size
    out.append(data[pos:])
    return b"".join(out)


def main():
    data = open(sys.argv[1], "rb").read()
    n = len(data)
    print(f"input: {sys.argv[1]}  {n:,} bytes")
    print(f"gzip -9 (wbits 15): {gz(data):,}")
    print(f"gzip -9 (wbits 12): {gz(data, 28):,}")
    print(f"gzip -9 (wbits  9): {gz(data, 25):,}")
    print(f"lzma (ceiling ref): {len(lzma.compress(data, preset=9)):,}")
    # census only the code region for speed: block hashing is O(n)
    # per size and the base64 runs carry no block-level signal
    for size in (32, 64, 128, 256):
        d = census(data, size)
        print(f"aligned census L={size:4}: duplicate bytes {d:,} "
              f"({100.0 * d / n:.1f}% of input)")
    factored = marker_factor(data)
    print(f"marker-factored (L=128, 8B markers): {len(factored):,} bytes, "
          f"gz {gz(factored):,}")
    print(f"plain gz:                            {gz(data):,}")


if __name__ == "__main__":
    main()
