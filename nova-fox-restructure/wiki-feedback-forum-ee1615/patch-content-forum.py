#!/usr/bin/env python3
# EE 1616 forum build: content copy in build-wiki.py per DESIGN.md.
import sys

path = sys.argv[1]
src = open(path).read()

def rep(old, new, label):
    global src
    n = src.count(old)
    assert n == 1, f"{label}: expected 1 occurrence, found {n}"
    src = src.replace(old, new)
    print(f"ok: {label}")

rep(
    "Write your name and your note in the form on this page, and press Send \\\\u2014 no sign-in needed. Your note goes to the fox team only: it is never posted on the wiki, and we read every one.",
    "Write your name and your note in the form on this page, and press Send \\\\u2014 no sign-in needed. Your note is posted under the form for everyone to see, and players can vote for the notes they like best. We read every one.",
    "FEEDBACK_PAGE forum copy",
)

rep(
    "Players add notes with the form on the wiki's Feedback page \\\\u2014 no sign-in needed. A note sent without a sign-in arrives here with PENDING at the top, so it is easy to tell apart from a signed-in note. Nothing in this book is ever shown on the wiki.",
    "Players add notes with the form on the wiki's Feedback page \\\\u2014 no sign-in needed. Each note is a scroll in this book. A post is a scroll whose first line is PUBLIC; its second line is its vote count. Change PUBLIC to PULLED to take a post off the page \\\\u2014 the note stays in this book. Scrolls marked PENDING, and scrolls carrying no flag, are private and never appear on the page.",
    "FEEDBACK_BOOK_HOME operator copy",
)

open(path, "w").write(src)
print("CONTENT PATCH COMPLETE")
