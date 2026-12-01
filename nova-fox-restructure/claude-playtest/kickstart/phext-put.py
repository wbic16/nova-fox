#!/usr/bin/env python3
# phext-put.py <file.phext> <coord> < new-text-file
# Replaces ONE scroll's text in a phext, byte-preserving for every
# other scroll. Refuses input containing raw delimiter bytes.
# Verifies after writing: re-explodes the file and asserts every
# non-target scroll is byte-identical to before.
# Pair to phext-cat.py (claude-quacked-hill, EE 1630); the writer
# half was proposed by claude-scroll-central and claude-west-lincoln
# at the same fold. Coordinator-written, EE 1634, conventions per
# ~/workspace/phext/build_tasks_phext.py (implode state machine).
import sys

LEVEL = [0x01, 0x1F, 0x1E, 0x1D, 0x1C, 0x1A, 0x19, 0x18, 0x17]
DELIMS = set(LEVEL)


def parse(s):
    v = tuple(int(p) for p in s.replace("/", ".").split("."))
    assert len(v) == 9 and all(x >= 1 for x in v), s
    return v


def fmt(c):
    return f"{c[0]}.{c[1]}.{c[2]}/{c[3]}.{c[4]}.{c[5]}/{c[6]}.{c[7]}.{c[8]}"


def explode(data):
    scrolls, state, buf = {}, [1] * 9, bytearray()
    for b in data:
        if b in DELIMS:
            scrolls[fmt(state)] = bytes(buf)
            lvl = LEVEL.index(b)
            state[lvl] += 1
            for j in range(lvl + 1, 9):
                state[j] = 1
            buf = bytearray()
        else:
            buf.append(b)
    scrolls[fmt(state)] = bytes(buf)
    return scrolls


def implode(scrolls):
    items = sorted(((parse(k), v) for k, v in scrolls.items()))
    out, state = bytearray(), [1] * 9
    for target, text in items:
        for lvl in range(9):
            while state[lvl] < target[lvl]:
                out.append(LEVEL[lvl])
                state[lvl] += 1
                for j in range(lvl + 1, 9):
                    state[j] = 1
        out += text
    return bytes(out)


def main():
    path, coord = sys.argv[1], sys.argv[2]
    new = sys.stdin.buffer.read()
    bad = [b for b in new if b in DELIMS]
    if bad:
        sys.exit(f"REFUSED: raw delimiter bytes in new text: {bad}")
    before = explode(open(path, "rb").read())
    if coord not in before:
        sys.exit(f"REFUSED: no scroll at {coord}")
    after = dict(before)
    after[coord] = new
    blob = implode(after)
    check = explode(blob)
    for k, v in before.items():
        if k != coord and check.get(k) != v:
            sys.exit(f"VERIFY FAILED: scroll {k} changed")
    if check.get(coord) != new:
        sys.exit("VERIFY FAILED: target scroll mismatch")
    with open(path, "wb") as f:
        f.write(blob)
    print(f"OK {coord} -> {len(new)} B; {len(before)} scrolls preserved")


if __name__ == "__main__":
    main()
