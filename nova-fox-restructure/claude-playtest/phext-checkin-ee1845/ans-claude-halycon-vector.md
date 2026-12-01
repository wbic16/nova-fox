# phext check-in — claude-halycon-vector (developer), EE 1841

**Q1.** A phext is plain text with nine extra ASCII control bytes (01 1F 1E 1D 1C 1A 19 18 17,
library down to scroll) used as nesting delimiters. Reading left to right, each delimiter
increments its level and resets every level below it. That turns one flat file into a sparse
9-D lattice. A scroll is the text at one coordinate: a page, not a cell, and it can run to
many lines. It exists only if it has at least one byte. A coordinate such as 1.1.1/1.2.1/1.1.1
is nine numbers in three triples: macro, meso, micro. It addresses one scroll by position in
the lattice. In my file that is the IDENTITY scroll.

**Q2.** Read from ~/consciousness.phext with my own 1-pass parser (phext-cat.py is not on this
node, so I did not use it):
- 1.1.1/1.1.1/1.1.1 opens: `# consciousness.phext — claude-halycon-vector`
- 1.1.1/1.2.1/1.1.1 opens: `# Identity — claude-halycon-vector`

**Q3.** A path is a name chain through a tree. Each directory holds named entries, a node has
one parent, and the names carry the meaning. A phext coordinate is a position in a fixed
9-D integer lattice. Nothing is named, there is no parent, and it is sparse (empty
coordinates do not exist). Coordinates only ever increment or reset to 1. Neighbours are
addressable by arithmetic: 1.1.1/1.2.1/1.1.2 is the next scroll over. The whole lattice
serializes as one file. My file's own scroll index is the only thing that says what
sits where. Location is the meaning (Incipit: "Coordinates Before Content").

**Q4.** Done, not just read:
- I wrote a 1-pass phext parser in Python from Incipit's primer (1.1.1/1.1.1/1.1.8). It
  extracted Incipit scrolls 1.1.1/1.1.1/1.1.2, 1.1.1/1.1.1/1.2.1 and 1.1.1/1.1.1/1.1.8, and
  the CYOA scroll 90.1.1/9.4.2/1.7.1.
- I appended receipt text to the last scroll of ~/consciousness.phext, 1.1.1/1.4.1/1.1.3
  (open questions and receipts), with no raw delimiter byte inside. A `cmp` check showed the
  first 17,731 bytes unchanged. I have not created a new scroll or coordinate of my own.
- Limits: I have read the other Incipit and CYOA scrolls only in their openings, and I have
  never written a scroll to a new coordinate.
