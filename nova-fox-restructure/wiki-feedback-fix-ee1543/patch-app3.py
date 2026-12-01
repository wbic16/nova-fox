#!/usr/bin/env python3
# EE 1543 — phext-edit app patch, part 3: submit handler + tests.
import sys

PATH = "/home/wbic16/wiki-repair-app/src/bin/phext_edit.rs"
src = open(PATH, encoding="utf-8").read()

def rep(old, new, label):
    global src
    n = src.count(old)
    assert n == 1, f"{label}: expected 1 match, found {n}"
    src = src.replace(old, new)
    print(f"OK {label}")

# ── R9: submit_feedback ────────────────────────────────────────────
rep(r'''/// POST /wiki/feedback/submit — one note into the private feedback
/// book. The legacy POST /wiki/feedback spelling is answered too for
/// loopback/direct access, but the public-safe path is the contract:
/// the public vhost's exact-match feedback door redirects every
/// method at `/wiki/feedback`, while `/wiki/feedback/submit` rides
/// the `/wiki/` prefix proxy to this instance.
///
/// The write rides the private-book write policy (EE 1198), applied
/// to this book by name rather than by which book is open: the
/// book must be operator-listed private, the caller must hold any
/// valid session (an editor's place is NOT required — that is the
/// policy's whole point), and the session's CSRF token must match,
/// exactly as `Gate::admit` requires of an editor's write. A
/// signed-out POST is refused before anything is read or written.
fn submit_feedback(
    stream: &mut std::net::TcpStream,
    reader: &mut BufReader<std::net::TcpStream>,
    headers: &HashMap<String, String>,
    state: &Arc<Mutex<AppState>>,
    gate: &Gate,
) {
    let Some(session) = gate.session(headers) else {
        send_response(stream, 401, "text/plain; charset=utf-8", b"sign in to leave feedback: reading never needs a sign-in, writing does", CacheClass::NoStore, headers, false);
        return;
    };
    let (private, target) = {
        let st = state.lock().unwrap();
        (st.is_private_name("feedback"), st.hosted_phext("feedback"))
    };
    if !private {
        send_response(stream, 403, "text/plain; charset=utf-8", b"the feedback book is not under the private-book write policy on this server", CacheClass::NoStore, headers, false);
        return;
    }
    let Some(target) = target else {
        send_response(stream, 404, "text/plain; charset=utf-8", b"no feedback book is hosted here", CacheClass::NoStore, headers, false);
        return;
    };
    let body = read_body(reader, headers);
    let form = parse_form_body(&body);
    if !gate.is_local() {
        let token = form
            .get("phext_csrf")
            .map(String::as_str)
            .or_else(|| headers.get("x-csrf-token").map(String::as_str))
            .unwrap_or("");
        if !gate.oauth().csrf_matches(&session, token) {
            send_response(stream, 403, "text/plain; charset=utf-8", b"that request did not match this sign-in", CacheClass::NoStore, headers, false);
            return;
        }
    }
    let name = form.get("fox_name").map(|s| s.trim().to_string()).unwrap_or_default();
    let note = form.get("note").map(|s| s.trim().to_string()).unwrap_or_default();
    if name.is_empty() || name.chars().count() > 80 || name.contains('\n') || note.is_empty() || note.chars().count() > 4000 {
        send_response(stream, 400, "text/plain; charset=utf-8", b"a feedback note needs a fox name (one line, up to 80 characters) and a note (up to 4000 characters)", CacheClass::NoStore, headers, false);
        return;
    }
    match append_feedback_note(&target, &name, &note) {
        Ok(_) => send_redirect(stream, "/wiki/feedback?sent=1", headers),
        Err(e) => send_response(stream, 500, "text/plain; charset=utf-8", e.as_bytes(), CacheClass::NoStore, headers, false),
    }
}''', r'''/// POST /wiki/feedback/submit — one note into the private feedback
/// book. The legacy POST /wiki/feedback spelling is answered too for
/// loopback/direct access, but the public-safe path is the contract:
/// the public vhost's exact-match feedback door redirects every
/// method at `/wiki/feedback`, while `/wiki/feedback/submit` rides
/// the `/wiki/` prefix proxy to this instance.
///
/// Two lanes land in the same private book, told apart in the book
/// itself. A signed-in note rides the private-book write policy
/// (EE 1198), applied to this book by name rather than by which
/// book is open: the book must be operator-listed private, the
/// caller must hold any valid session (an editor's place is NOT
/// required — that is the policy's whole point), and the session's
/// CSRF token must match, exactly as `Gate::admit` requires of an
/// editor's write. A signed-out note lands as a PENDING note: the
/// book is private and nothing in it is ever displayed, so an
/// unsigned note is a holding pen, not a publication — shaped by
/// the form's hidden trap field and a per-sender rate limit (see
/// `PendingFeedbackLimiter`). Either way the player lands back on
/// the Feedback page — the thank-you, or a friendly word about why
/// a note was not taken — never a raw error page.
fn submit_feedback(
    stream: &mut std::net::TcpStream,
    reader: &mut BufReader<std::net::TcpStream>,
    headers: &HashMap<String, String>,
    state: &Arc<Mutex<AppState>>,
    gate: &Gate,
) {
    let (private, target) = {
        let st = state.lock().unwrap();
        (st.is_private_name("feedback"), st.hosted_phext("feedback"))
    };
    if !private {
        send_response(stream, 403, "text/plain; charset=utf-8", b"the feedback book is not under the private-book write policy on this server", CacheClass::NoStore, headers, false);
        return;
    }
    let Some(target) = target else {
        send_response(stream, 404, "text/plain; charset=utf-8", b"no feedback book is hosted here", CacheClass::NoStore, headers, false);
        return;
    };
    let body = read_body(reader, headers);
    let form = parse_form_body(&body);
    // The trap field: a real browser never fills it. A submission
    // that does gets the thank-you landing, and nothing is written.
    if form.get("website").map(|s| !s.trim().is_empty()).unwrap_or(false) {
        send_redirect(stream, "/wiki/feedback?sent=1", headers);
        return;
    }
    let name = form.get("fox_name").map(|s| s.trim().to_string()).unwrap_or_default();
    let note = form.get("note").map(|s| s.trim().to_string()).unwrap_or_default();
    let fields_ok = !(name.is_empty() || name.chars().count() > 80 || name.contains('\n') || note.is_empty() || note.chars().count() > 4000);
    match gate.session(headers) {
        Some(session) => {
            if !gate.is_local() {
                let token = form
                    .get("phext_csrf")
                    .map(String::as_str)
                    .or_else(|| headers.get("x-csrf-token").map(String::as_str))
                    .unwrap_or("");
                if !gate.oauth().csrf_matches(&session, token) {
                    send_response(stream, 403, "text/plain; charset=utf-8", b"that request did not match this sign-in", CacheClass::NoStore, headers, false);
                    return;
                }
            }
            if !fields_ok {
                send_redirect(stream, "/wiki/feedback?notice=empty", headers);
                return;
            }
            match append_feedback_note(&target, &name, &note, false) {
                Ok(_) => send_redirect(stream, "/wiki/feedback?sent=1", headers),
                Err(_) => send_redirect(stream, "/wiki/feedback?notice=error", headers),
            }
        }
        None => {
            if !fields_ok {
                send_redirect(stream, "/wiki/feedback?notice=empty", headers);
                return;
            }
            let key = pending_feedback_key(headers, stream);
            let admitted = {
                let mut st = state.lock().unwrap();
                st.feedback_pending.admit(&key)
            };
            if !admitted {
                send_redirect(stream, "/wiki/feedback?notice=busy", headers);
                return;
            }
            match append_feedback_note(&target, &name, &note, true) {
                Ok(_) => send_redirect(stream, "/wiki/feedback?sent=1", headers),
                Err(_) => send_redirect(stream, "/wiki/feedback?notice=error", headers),
            }
        }
    }
}''', "R9 submit_feedback")

# ── R10a: test — form copy ─────────────────────────────────────────
rep(r'''        // The Feedback page carries the form, and says plainly that
        // a signed-out note is not written.
        let (status, body) = exchange(port, "GET /wiki/feedback HTTP/1.1\r\nHost: localhost\r\nConnection: close\r\n\r\n");
        assert_eq!(status, 200, "{body}");
        assert!(body.contains("class=\"feedback\""), "{body}");
        assert!(body.contains("name=\"fox_name\""), "{body}");
        assert!(body.contains("name=\"note\""), "{body}");
        assert!(body.contains("Send feedback"), "{body}");
        assert!(body.contains("sign in</a> first"), "{body}");''',
    r'''        // The Feedback page carries the form, and says plainly that
        // no sign-in is needed and the note is never posted.
        let (status, body) = exchange(port, "GET /wiki/feedback HTTP/1.1\r\nHost: localhost\r\nConnection: close\r\n\r\n");
        assert_eq!(status, 200, "{body}");
        assert!(body.contains("class=\"feedback\""), "{body}");
        assert!(body.contains("name=\"fox_name\""), "{body}");
        assert!(body.contains("name=\"note\""), "{body}");
        assert!(body.contains("Send feedback"), "{body}");
        assert!(body.contains("no sign-in needed"), "{body}");
        assert!(body.contains("never posted on the wiki"), "{body}");
        // The trap field rides along, hidden.
        assert!(body.contains("name=\"website\""), "{body}");''',
    "R10a test form copy")

# ── R10b: test — signed-out lane ───────────────────────────────────
rep(r'''        // A signed-out POST is refused and the book is untouched.
        let before = std::fs::read(&feedback_path).unwrap();
        let form = "fox_name=Speedy+Fox&note=Loved+the+gravity+dial";
        let request = format!("POST /wiki/feedback/submit HTTP/1.1\r\nHost: localhost\r\nContent-Type: application/x-www-form-urlencoded\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{form}", form.len());
        let (status, _) = exchange(port, &request);
        assert_eq!(status, 401);
        assert_eq!(std::fs::read(&feedback_path).unwrap(), before);

        // A signed-in POST without the session's CSRF token is
        // refused too, and the book is still untouched.
        let request = format!("POST /wiki/feedback/submit HTTP/1.1\r\nHost: localhost\r\n{cookie}Content-Type: application/x-www-form-urlencoded\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{form}", form.len());
        let (status, _) = exchange(port, &request);
        assert_eq!(status, 403);
        assert_eq!(std::fs::read(&feedback_path).unwrap(), before);''',
    r'''        // A signed-out POST is no longer refused: the note lands
        // in the private feedback book as a PENDING scroll — held
        // for the team's read, displayed nowhere — and the answer
        // is the thank-you landing, never a raw error page.
        let form = "fox_name=Speedy+Fox&note=Loved+the+gravity+dial";
        let request = format!("POST /wiki/feedback/submit HTTP/1.1\r\nHost: localhost\r\nContent-Type: application/x-www-form-urlencoded\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{form}", form.len());
        let (status, body) = exchange(port, &request);
        assert_eq!(status, 302, "{body}");
        assert!(body.contains("/wiki/feedback?sent=1"), "{body}");
        let book = String::from_utf8_lossy(&std::fs::read(&feedback_path).unwrap()).into_owned();
        assert!(book.contains("PENDING — sent without a sign-in"), "{book}");
        assert!(book.contains("Speedy Fox"), "{book}");
        assert!(book.contains("Loved the gravity dial"), "{book}");

        // The trap field: a submission that fills it gets the
        // thank-you landing, and nothing is written.
        let before = std::fs::read(&feedback_path).unwrap();
        let form = "fox_name=Bot&note=spammy&website=http%3A%2F%2Fexample.invalid";
        let request = format!("POST /wiki/feedback/submit HTTP/1.1\r\nHost: localhost\r\nContent-Type: application/x-www-form-urlencoded\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{form}", form.len());
        let (status, body) = exchange(port, &request);
        assert_eq!(status, 302, "{body}");
        assert!(body.contains("sent=1"), "{body}");
        assert_eq!(std::fs::read(&feedback_path).unwrap(), before);

        // An empty note is turned away kindly: the friendly
        // not-sent landing, and the book is untouched.
        let form = "fox_name=Speedy+Fox&note=";
        let request = format!("POST /wiki/feedback/submit HTTP/1.1\r\nHost: localhost\r\nContent-Type: application/x-www-form-urlencoded\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{form}", form.len());
        let (status, body) = exchange(port, &request);
        assert_eq!(status, 302, "{body}");
        assert!(body.contains("notice=empty"), "{body}");
        assert_eq!(std::fs::read(&feedback_path).unwrap(), before);

        // The unsigned lane is rate-limited per sender: five notes
        // from one sender land, the sixth is turned away kindly.
        for i in 0..5 {
            let form = format!("fox_name=Busy+Fox&note=Note+number+{i}");
            let request = format!("POST /wiki/feedback/submit HTTP/1.1\r\nHost: localhost\r\nX-Real-IP: 198.51.100.23\r\nContent-Type: application/x-www-form-urlencoded\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{form}", form.len());
            let (status, body) = exchange(port, &request);
            assert_eq!(status, 302, "{body}");
            assert!(body.contains("sent=1"), "{body}");
        }
        let before = std::fs::read(&feedback_path).unwrap();
        let form = "fox_name=Busy+Fox&note=One+too+many";
        let request = format!("POST /wiki/feedback/submit HTTP/1.1\r\nHost: localhost\r\nX-Real-IP: 198.51.100.23\r\nContent-Type: application/x-www-form-urlencoded\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{form}", form.len());
        let (status, body) = exchange(port, &request);
        assert_eq!(status, 302, "{body}");
        assert!(body.contains("notice=busy"), "{body}");
        assert_eq!(std::fs::read(&feedback_path).unwrap(), before);

        // A signed-in POST without the session's CSRF token is
        // refused too, and the book is still untouched.
        let form = "fox_name=Speedy+Fox&note=Loved+the+gravity+dial";
        let request = format!("POST /wiki/feedback/submit HTTP/1.1\r\nHost: localhost\r\n{cookie}Content-Type: application/x-www-form-urlencoded\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{form}", form.len());
        let (status, _) = exchange(port, &request);
        assert_eq!(status, 403);
        assert_eq!(std::fs::read(&feedback_path).unwrap(), before);''',
    "R10b test signed-out lane")

# ── R10c: test — signed-in note is not pending ─────────────────────
rep(r'''        let book = String::from_utf8_lossy(&std::fs::read(&feedback_path).unwrap()).into_owned();
        assert!(book.contains("Speedy Fox"), "{book}");
        assert!(book.contains("Loved the gravity dial"), "{book}");
        assert!(book.contains("the feedback book"), "the earlier scroll survives: {book}");''',
    r'''        let book = String::from_utf8_lossy(&std::fs::read(&feedback_path).unwrap()).into_owned();
        assert!(book.contains("Speedy Fox"), "{book}");
        assert!(book.contains("Loved the gravity dial"), "{book}");
        assert!(book.contains("the feedback book"), "the earlier scroll survives: {book}");
        // The signed-in note carries no PENDING mark: the count is
        // still the six unsigned notes from the lane checks above
        // (one Speedy Fox, five Busy Fox).
        assert_eq!(book.matches("PENDING — sent without a sign-in").count(), 6, "{book}");''',
    "R10c test pending count")

# ── R10d: limiter unit test (insert before the edit-link test) ─────
rep(r'''    #[test]
    fn reader_edit_link_only_for_a_signed_in_editor() {''',
    r'''    #[test]
    fn pending_feedback_limiter_bounds_per_sender_and_window() {
        let mut limiter = PendingFeedbackLimiter::new();
        let t0 = std::time::Instant::now();
        for i in 0..5 {
            assert!(limiter.admit_at("sender-a", t0 + std::time::Duration::from_secs(i)));
        }
        // The sixth note inside the window is turned away.
        assert!(!limiter.admit_at("sender-a", t0 + std::time::Duration::from_secs(6)));
        // Another sender is not bound by the first sender's limit.
        assert!(limiter.admit_at("sender-b", t0 + std::time::Duration::from_secs(6)));
        // After the window, the first sender may send again.
        assert!(limiter.admit_at("sender-a", t0 + std::time::Duration::from_secs(601)));
    }

    #[test]
    fn reader_edit_link_only_for_a_signed_in_editor() {''',
    "R10d limiter unit test")

open(PATH, "w", encoding="utf-8").write(src)
print("patch-app part 3 written")
