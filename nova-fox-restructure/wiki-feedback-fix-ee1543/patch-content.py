#!/usr/bin/env python3
# EE 1543 — wikibox content patch: feedback no longer asks for sign-in.
# The book's escape convention is kept: \\u2014 below is the file-level
# two-backslash sequence the builder writes into the book.
import sys

PATH = "/home/wbic16/wikibox-repo/nova-fox/build-wiki.py"
src = open(PATH, encoding="utf-8").read()

def rep(old, new, label):
    global src
    n = src.count(old)
    assert n == 1, f"{label}: expected 1 match, found {n}"
    src = src.replace(old, new)
    print(f"OK {label}")

# ── C1: front page welcome line ────────────────────────────────────
rep(r'''Welcome to the Nova Fox wiki \\u2014 the guide to the game. Read everything here without signing in. Sign in only to leave feedback, or to help tend the pages.''',
    r'''Welcome to the Nova Fox wiki \\u2014 the guide to the game. Read everything here without signing in, and leave feedback whenever you like \\u2014 no sign-in needed. Sign in only to help tend the pages.''',
    "C1 front welcome")

# ── C2: front page closing line ────────────────────────────────────
rep(r'''Reading never needs a sign-in. To leave feedback or help with a page, use the sign-in link at the top of the page \\u2014 it brings you right back here.''',
    r'''Reading never needs a sign-in, and neither does feedback \\u2014 the form is right on the Feedback page. To help tend a page, use the sign-in link at the top of the page \\u2014 it brings you right back here.''',
    "C2 front closing")

# ── C3: Feedback page instructions ─────────────────────────────────
rep(r'''To send a note, sign in first \\u2014 the sign-in link is at the top of the page. Signing in is needed to send, so every note carries a name and the notes stay kind. Reading never needs a sign-in.

Then write your name and your note in the form on this page, and press Send.

We read every note. Notes become plans, plans become updates, and shipped updates land in What's New.''',
    r'''Write your name and your note in the form on this page, and press Send \\u2014 no sign-in needed. Your note goes to the fox team only: it is never posted on the wiki, and we read every one.

Notes become plans, plans become updates, and shipped updates land in What's New.''',
    "C3 feedback page")

# ── C4: feedback book home (Will's reading surface) ────────────────
rep(r'''To add a note: sign in, then write your name and your note, and press Send. Signing in is needed to send, so every note carries a name and the notes stay kind.''',
    r'''Players add notes with the form on the wiki's Feedback page \\u2014 no sign-in needed. A note sent without a sign-in arrives here with PENDING at the top, so it is easy to tell apart from a signed-in note. Nothing in this book is ever shown on the wiki.''',
    "C4 feedback book home")

open(PATH, "w", encoding="utf-8").write(src)
print("patch-content written")
