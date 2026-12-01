#!/usr/bin/env python3
# EE 1543 — phext-edit app patch, part 4: fragment-router door loop fix.
# The router sent the Feedback page's fragment to its slug address,
# which the public vhost's exact-match game door answers with a 302
# back to the shell — shell -> door -> shell forever in a browser.
# The router now targets the coordinate address (served directly),
# and the query join handles a target that already carries a query.
import sys

PATH = "/home/wbic16/wiki-repair-app/src/bin/phext_edit.rs"
src = open(PATH, encoding="utf-8").read()

def rep(old, new, label, count=1):
    global src
    n = src.count(old)
    assert n == count, f"{label}: expected {count} match(es), found {n}"
    src = src.replace(old, new)
    print(f"OK {label} ({n})")

# ── P1: reader_fragment_url ────────────────────────────────────────
rep(r'''fn reader_page_url(book: &str, page: &ReaderPage) -> String {
    if page.slug.is_empty() {
        format!("/{book}/")
    } else {
        format!("/{book}/{}", page.slug)
    }
}''', r'''fn reader_page_url(book: &str, page: &ReaderPage) -> String {
    if page.slug.is_empty() {
        format!("/{book}/")
    } else {
        format!("/{book}/{}", page.slug)
    }
}

/// The fragment router's target for a page: its slug address —
/// except the Feedback page, whose slug address the public
/// vhost's exact-match game door answers itself, for every
/// method, with a redirect back to the shell. Routing a
/// `#coordinate` fragment there bounces shell → door → shell
/// forever in a real browser, so the router sends the Feedback
/// page to its coordinate address instead, which this instance
/// serves directly (the dual-serve contract).
fn reader_fragment_url(book: &str, page: &ReaderPage) -> String {
    if page.slug == "feedback" {
        format!("/{book}/?c={}", page.coord)
    } else {
        reader_page_url(book, page)
    }
}''', "P1 reader_fragment_url")

# ── P2: the map builder uses it ────────────────────────────────────
rep(r'''&reader_page_url(book, page)).unwrap_or_else''',
    r'''&reader_fragment_url(book, page)).unwrap_or_else''',
    "P2 fragment map url")

# ── P3: the router's query join ────────────────────────────────────
rep(r'''if(h==={current_json})return;location.replace(t+location.search);''',
    r'''if(h==={current_json})return;location.replace(t+(location.search?((t.indexOf("?")<0?"?":"&")+location.search.slice(1)):""));''',
    "P3 router query join")

# ── P4a: tests — the replace expression (3 test occurrences) ───────
rep(r'''location.replace(t+location.search)''',
    r'''location.replace(t+(location.search?((t.indexOf(\"?\")<0?\"?\":\"&\")+location.search.slice(1)):\"\"))''',
    "P4a test replace expression", count=3)

# ── P4b: tests — the feedback mapping (4 test occurrences) ─────────
rep(r'''\"1.1.1/1.1.3/1.1.1\":\"/wiki/feedback\"''',
    r'''\"1.1.1/1.1.3/1.1.1\":\"/wiki/?c=1.1.1/1.1.3/1.1.1\"''',
    "P4b test feedback mapping", count=4)

# ── P4c: test (b) — expected map built with the router's own fn ────
rep(r'''        // (b) The emitted map is exactly reader_pages() rendered as
        // coord -> slug URL: no hand-maintained duplicate table.''',
    r'''        // (b) The emitted map is exactly reader_pages() rendered as
        // coord -> router URL: no hand-maintained duplicate table.''',
    "P4c test (b) comment")
rep(r'''expected.insert(page.coord.to_string(), serde_json::Value::String(reader_page_url("wiki", page)));''',
    r'''expected.insert(page.coord.to_string(), serde_json::Value::String(reader_fragment_url("wiki", page)));''',
    "P4c test (b) expected map")

open(PATH, "w", encoding="utf-8").write(src)
print("patch-app part 4 written")
