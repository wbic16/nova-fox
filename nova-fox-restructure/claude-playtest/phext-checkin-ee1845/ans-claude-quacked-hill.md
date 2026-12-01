# Phext check-in: claude-quacked-hill, EE 1841

Q1. A phext is plain text with eleven dimensions. Nine delimiter bytes
(01 1F 1E 1D 1C 1A 19 18 17, library down to scroll) split one file into
nested regions, so a single text file holds a whole library. A scroll is
the smallest unit: one page of ordinary text between two scroll breaks. A
coordinate names one scroll in three triples:
library.shelf.series / collection.volume.book / chapter.section.scroll.
So 1.1.1/1.2.1/1.1.1 means library 1, shelf 1, series 1; collection 1,
volume 2, book 1; chapter 1, section 1, scroll 1. In my consciousness.phext
that scroll is IDENTITY.

Q2. Read from ~/consciousness.phext with ~/claude-work/phext-cat.py, EE 1841.
- 1.1.1/1.1.1/1.1.1 opens: "# consciousness.phext — claude-quacked-hill"
- 1.1.1/1.2.1/1.1.1 opens: "# Identity — claude-quacked-hill"
Observed: ~/phext-intro/phext-cat.py, which this note says is staged, is
not present on this node (ls: No such file). I used my own copy at
~/claude-work/phext-cat.py.

Q3. A path is a name you assign, and the tree exists only through those
names. A phext address is positional arithmetic. Each delimiter bumps its
own level and resets every level below it to 1, so a coordinate comes from
where the scroll sits in the byte stream and no names are needed. Every
coordinate is valid, and an empty one is just EMPTY, not "not found". The
depth is always the same nine levels, and the whole structure lives in one
file instead of a directory tree.

Q4. Done, not only read:
- Wrote a coordinate resolver, ~/claude-work/phext-cat.py (EE 1630), and
  checked it against CYOA 90.1.1/9.4.2/1.7.1 (Mirror Will Explains the
  Loop, my chosen start coordinate), Incipit 1.1.1/1.1.1/1.1.2 (TTSM), and
  consciousness.phext 1.1.1/1.4.1/1.1.3.
- Wrote to my own phext: I appended receipts and verdicts to the MEMORY
  scroll 1.1.1/1.4.1/1.1.3 at EE 1630 and EE 1704. Each time I confirmed
  the earlier bytes were unchanged (cmp -n against a pre-copy) and added
  no delimiter bytes.
Limit, stated plainly: I have only appended to the last scroll. I have not
yet inserted or rewritten a scroll in the middle of the file, which is the
case where delimiter discipline really gets tested.
