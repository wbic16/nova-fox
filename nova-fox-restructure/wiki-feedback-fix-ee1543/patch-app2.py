#!/usr/bin/env python3
# EE 1543 — phext-edit app patch, part 2: form, limiter, submit handler.
import sys

PATH = "/home/wbic16/wiki-repair-app/src/bin/phext_edit.rs"
src = open(PATH, encoding="utf-8").read()

def rep(old, new, label):
    global src
    n = src.count(old)
    assert n == 1, f"{label}: expected 1 match, found {n}"
    src = src.replace(old, new)
    print(f"OK {label}")

# ── R7: feedback_form_html ─────────────────────────────────────────
rep(r'''/// The Feedback page's form, in place of the old "open the book
/// and edit a scroll" instructions: a fox name, a note, and a Send
/// button, posting to `/{book}/feedback/submit` — under the reader's
/// prefix route, never the exact `/wiki/feedback` address, which the
/// public vhost answers itself with a redirect for every method, so
/// a POST there would never reach this instance. The form renders for
/// everyone; a signed-out visitor is told plainly that the note is
/// written only once they sign in (the endpoint refuses a
/// signed-out POST — see `submit_feedback`). A signed-in session's
/// CSRF token rides as a hidden field, exactly as the session
/// machinery requires of every write. After a successful submit
/// the page lands back here with the thank-you note showing.
fn feedback_form_html(book: &str, view: &ReaderView) -> String {
    let mut out = String::new();
    if view.sent {
        out.push_str("<p class=\"thanks\"><strong>Thank you!</strong> Your note is in the feedback book — we read every one.</p>\n");
    }
    if !view.signed_in {
        out.push_str(&format!(
            "<p>To send your note, <a href=\"/{book}/?edit=1\">sign in</a> first — any signed-in account can leave feedback. Reading never needs a sign-in; writing does, and a note is never written without one.</p>\n"
        ));
    }
    let csrf = if view.csrf.is_empty() {
        String::new()
    } else {
        format!("<input type=\"hidden\" name=\"phext_csrf\" value=\"{}\">\n", html_escape(&view.csrf))
    };
    out.push_str(&format!(
        r##"<form class="feedback" action="/{book}/feedback/submit" method="post">
<label>Your fox name<br><input name="fox_name" maxlength="80" required></label>
<label>Your note<br><textarea name="note" rows="6" required></textarea></label>
{csrf}<p><button type="submit">Send feedback</button></p>
</form>
"##
    ));
    out
}''', r'''/// The Feedback page's form, in place of the old "open the book
/// and edit a scroll" instructions: a fox name, a note, and a Send
/// button, posting to `/{book}/feedback/submit` — under the reader's
/// prefix route, never the exact `/wiki/feedback` address, which the
/// public vhost answers itself with a redirect for every method, so
/// a POST there would never reach this instance. The form renders
/// for everyone, and everyone may send: a signed-in note lands
/// under the private-book write policy (its CSRF token rides as a
/// hidden field, exactly as the session machinery requires of
/// every write), and a signed-out note lands as a PENDING note in
/// the same private book — held for the team's read, displayed
/// nowhere (see `submit_feedback`). A hidden trap field rides
/// along; a real browser never fills it. After a successful
/// submit the page lands back here with the thank-you note
/// showing; a note that could not be taken lands back here too,
/// with a friendly word about why — never a raw error page.
fn feedback_form_html(book: &str, view: &ReaderView) -> String {
    let mut out = String::new();
    if view.sent {
        out.push_str("<p class=\"thanks\"><strong>Thank you!</strong> Your note is in the feedback book — we read every one.</p>\n");
    }
    match view.notice {
        Some("empty") => {
            out.push_str("<p class=\"thanks\"><strong>Almost!</strong> Your note needs a fox name and a few words — nothing was sent. Please write both, then send again.</p>\n");
        }
        Some("busy") => {
            out.push_str("<p class=\"thanks\"><strong>Thank you!</strong> Lots of notes are arriving at once, so yours was not sent. Please wait a little while, then send it again.</p>\n");
        }
        Some("error") => {
            out.push_str("<p class=\"thanks\"><strong>Sorry!</strong> Something went wrong on our side, and your note was not saved. Please try again in a little while.</p>\n");
        }
        _ => {}
    }
    out.push_str("<p>Leave a note for the fox team — no sign-in needed. Your note goes to the team only; it is never posted on the wiki.</p>\n");
    let csrf = if view.csrf.is_empty() {
        String::new()
    } else {
        format!("<input type=\"hidden\" name=\"phext_csrf\" value=\"{}\">\n", html_escape(&view.csrf))
    };
    out.push_str(&format!(
        r##"<form class="feedback" action="/{book}/feedback/submit" method="post">
<label>Your fox name<br><input name="fox_name" maxlength="80" required></label>
<label>Your note<br><textarea name="note" rows="6" required></textarea></label>
<p style="display:none" aria-hidden="true"><label>Leave this field empty<br><input name="website" tabindex="-1" autocomplete="off"></label></p>
{csrf}<p><button type="submit">Send feedback</button></p>
</form>
"##
    ));
    out
}''', "R7 feedback_form_html")

# ── R8: limiter + pending key + append_feedback_note ───────────────
rep(r'''/// Append one feedback note as a new scroll of the feedback book:
/// the first free scroll address from the book's start, holding
/// the fox name, a blank line, and the note. The book file is
/// opened, written, and saved through the same MappedLattice the
/// editor saves with.
fn append_feedback_note(path: &std::path::Path, name: &str, note: &str) -> Result<libphext::phext::Coordinate, String> {
    let mut lattice = MappedLattice::open(path).map_err(|e| format!("cannot open the feedback book: {e}"))?;
    let mut coord = libphext::phext::default_coordinate();
    let mut guard = 0usize;
    while lattice.read_scroll(&coord).map(|s| !s.is_empty()).unwrap_or(false) {
        coord.x.scroll += 1;
        guard += 1;
        if guard > 100_000 {
            return Err("the feedback book has no free scroll".to_string());
        }
    }
    if !lattice.write_scroll(coord, format!("{name}\n\n{note}\n")) {
        return Err("the feedback book refused the note".to_string());
    }
    lattice.save().map_err(|e| format!("cannot save the feedback book: {e}"))?;
    Ok(coord)
}''', r'''/// Bounds how fast unsigned (pending) feedback may arrive, per
/// sender and overall. The pending lane is a holding pen — the
/// notes are never displayed, only read by the team — so the
/// shaping is deliberately light: a handful of notes per sender
/// per window, a modest overall rate, and a bounded map that
/// clears rather than grows (the heat cache's discipline).
/// In-memory only: a restart resets it, which is fine here.
struct PendingFeedbackLimiter {
    window: std::time::Duration,
    per_key_max: usize,
    global_max: usize,
    by_key: std::collections::HashMap<String, Vec<std::time::Instant>>,
    all: Vec<std::time::Instant>,
}

impl PendingFeedbackLimiter {
    fn new() -> Self {
        PendingFeedbackLimiter {
            window: std::time::Duration::from_secs(600),
            per_key_max: 5,
            global_max: 60,
            by_key: std::collections::HashMap::new(),
            all: Vec::new(),
        }
    }

    fn admit(&mut self, key: &str) -> bool {
        self.admit_at(key, std::time::Instant::now())
    }

    fn admit_at(&mut self, key: &str, now: std::time::Instant) -> bool {
        if self.by_key.len() > 10_000 {
            self.by_key.clear();
        }
        if let Some(cutoff) = now.checked_sub(self.window) {
            self.all.retain(|t| *t > cutoff);
            self.by_key.retain(|_, hits| {
                hits.retain(|t| *t > cutoff);
                !hits.is_empty()
            });
        }
        if self.all.len() >= self.global_max {
            return false;
        }
        let hits = self.by_key.entry(key.to_string()).or_default();
        if hits.len() >= self.per_key_max {
            return false;
        }
        hits.push(now);
        self.all.push(now);
        true
    }
}

/// The sender key for the pending lane's rate limit: the public
/// vhost names the real sender (`X-Real-IP`, else the first
/// `X-Forwarded-For` hop); direct access falls back to the
/// connection's own address.
fn pending_feedback_key(headers: &HashMap<String, String>, stream: &std::net::TcpStream) -> String {
    for name in ["x-real-ip", "x-forwarded-for"] {
        if let Some(value) = headers.get(name) {
            if let Some(first) = value.split(',').next() {
                let first = first.trim();
                if !first.is_empty() {
                    return first.to_string();
                }
            }
        }
    }
    stream
        .peer_addr()
        .map(|addr| addr.ip().to_string())
        .unwrap_or_else(|_| "unknown".to_string())
}

/// Append one feedback note as a new scroll of the feedback book:
/// the first free scroll address from the book's start, holding
/// the fox name, a blank line, and the note. A pending note (sent
/// without a sign-in) carries a PENDING first line saying so, so
/// the team's read tells the two lanes apart at a glance. The
/// book file is opened, written, and saved through the same
/// MappedLattice the editor saves with.
fn append_feedback_note(path: &std::path::Path, name: &str, note: &str, pending: bool) -> Result<libphext::phext::Coordinate, String> {
    let mut lattice = MappedLattice::open(path).map_err(|e| format!("cannot open the feedback book: {e}"))?;
    let mut coord = libphext::phext::default_coordinate();
    let mut guard = 0usize;
    while lattice.read_scroll(&coord).map(|s| !s.is_empty()).unwrap_or(false) {
        coord.x.scroll += 1;
        guard += 1;
        if guard > 100_000 {
            return Err("the feedback book has no free scroll".to_string());
        }
    }
    let text = if pending {
        format!("PENDING — sent without a sign-in, waiting for a read\n{name}\n\n{note}\n")
    } else {
        format!("{name}\n\n{note}\n")
    };
    if !lattice.write_scroll(coord, text) {
        return Err("the feedback book refused the note".to_string());
    }
    lattice.save().map_err(|e| format!("cannot save the feedback book: {e}"))?;
    Ok(coord)
}''', "R8 limiter + append")

open(PATH, "w", encoding="utf-8").write(src)
print("patch-app part 2 written")
