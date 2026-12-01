#!/usr/bin/env python3
# EE 1543 — phext-edit app patch: unsigned (pending) feedback lane.
# Exact-match replacements; every one must match exactly once.
import sys

PATH = "/home/wbic16/wiki-repair-app/src/bin/phext_edit.rs"
src = open(PATH, encoding="utf-8").read()

def rep(old, new, label):
    global src
    n = src.count(old)
    assert n == 1, f"{label}: expected 1 match, found {n}"
    src = src.replace(old, new)
    print(f"OK {label}")

# ── R1: AppState field ─────────────────────────────────────────────
rep(r'''    /// Serialized /api/heatmap responses, keyed by file path + query —
    /// see `heat_map_json`. Bounded; cleared when full.
    heat_cache: std::collections::HashMap<String, (u64, std::time::SystemTime, String)>,
}''', r'''    /// Serialized /api/heatmap responses, keyed by file path + query —
    /// see `heat_map_json`. Bounded; cleared when full.
    heat_cache: std::collections::HashMap<String, (u64, std::time::SystemTime, String)>,
    /// Rate limiter for unsigned (pending) feedback submissions —
    /// see `PendingFeedbackLimiter`. In-memory only: a restart
    /// resets it, which is fine for a holding pen.
    feedback_pending: PendingFeedbackLimiter,
}''', "R1 AppState field")

# ── R2: AppState constructor ───────────────────────────────────────
rep(r'''heat_cache: std::collections::HashMap::new() }''',
    r'''heat_cache: std::collections::HashMap::new(), feedback_pending: PendingFeedbackLimiter::new() }''',
    "R2 AppState constructor")

# ── R3: ReaderView field ───────────────────────────────────────────
rep(r'''/// Edit link rides only on an editor's session, the feedback form
/// carries the session's CSRF token, and `sent` marks the
/// thank-you landing after a feedback submit.
#[derive(Default)]
struct ReaderView {
    signed_in: bool,
    can_edit: bool,
    csrf: String,
    sent: bool,
}''', r'''/// Edit link rides only on an editor's session, the feedback form
/// carries the session's CSRF token, `sent` marks the
/// thank-you landing after a feedback submit, and `notice` marks
/// a friendly not-sent landing (`empty`, `busy`, or `error`), so
/// a player is never handed a raw error page.
#[derive(Default)]
struct ReaderView {
    signed_in: bool,
    can_edit: bool,
    csrf: String,
    sent: bool,
    notice: Option<&'static str>,
}''', "R3 ReaderView field")

# ── R4: reader_view + feedback_notice helper ───────────────────────
rep(r'''/// The reader view for the session asking, if any.
fn reader_view(gate: &Gate, headers: &HashMap<String, String>, sent: bool) -> ReaderView {
    match gate.session(headers) {
        Some(session) => ReaderView {
            signed_in: true,
            can_edit: gate.is_editor(&session),
            csrf: session.csrf.clone(),
            sent,
        },
        None => ReaderView { sent, ..ReaderView::default() },
    }
}''', r'''/// The feedback form's friendly not-sent landing, from the
/// `notice` query parameter: only the three known keys are
/// honoured; anything else is no notice at all.
fn feedback_notice(path: &str) -> Option<&'static str> {
    match query_param(path, "notice").as_deref() {
        Some("empty") => Some("empty"),
        Some("busy") => Some("busy"),
        Some("error") => Some("error"),
        _ => None,
    }
}

/// The reader view for the session asking, if any.
fn reader_view(gate: &Gate, headers: &HashMap<String, String>, sent: bool, notice: Option<&'static str>) -> ReaderView {
    match gate.session(headers) {
        Some(session) => ReaderView {
            signed_in: true,
            can_edit: gate.is_editor(&session),
            csrf: session.csrf.clone(),
            sent,
            notice,
        },
        None => ReaderView { sent, notice, ..ReaderView::default() },
    }
}''', "R4 reader_view")

# ── R5: call site 1 (reader routes) ────────────────────────────────
rep(r'''    let view = reader_view(gate, headers, query_param(path, "sent").as_deref() == Some("1"));''',
    r'''    let view = reader_view(gate, headers, query_param(path, "sent").as_deref() == Some("1"), feedback_notice(path));''',
    "R5 call site 1")

# ── R6: call site 2 (coordinate route) ─────────────────────────────
rep(r'''                let view = reader_view(gate, &headers, query_param(&path, "sent").as_deref() == Some("1"));''',
    r'''                let view = reader_view(gate, &headers, query_param(&path, "sent").as_deref() == Some("1"), feedback_notice(&path));''',
    "R6 call site 2")

open(PATH, "w", encoding="utf-8").write(src)
print("patch-app part 1 written")
