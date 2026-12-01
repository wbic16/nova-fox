#!/usr/bin/env python3
# EE 1616 forum build: update the feedback tests in phext_edit.rs.
# Changed pre-existing assertions (named in RESULT.md):
#  T1. Feedback page copy: "never posted on the wiki" -> forum copy
#      ("Notes are posted here for everyone to see"), plus the list
#      heading and the empty-list line now render.
#  T2. Signed-out submit: lands a PUBLIC scroll with `votes: 0`
#      (was: a PENDING scroll); the post is then visible in the
#      rendered list at ▲ 0.
#  T3. Signed-in submit: the PENDING-count==6 assertion becomes
#      PUBLIC-format assertions (7 PUBLIC posts, 0 PENDING).
import sys

path = sys.argv[1]
src = open(path).read()

def rep(old, new, label):
    global src
    n = src.count(old)
    assert n == 1, f"{label}: expected 1 occurrence, found {n}"
    src = src.replace(old, new)
    print(f"ok: {label}")

# ---- T1: page copy + list chrome ----
rep(
"""        // The Feedback page carries the form, and says plainly that
        // no sign-in is needed and the note is never posted.
        let (status, body) = exchange(port, "GET /wiki/feedback HTTP/1.1\\r\\nHost: localhost\\r\\nConnection: close\\r\\n\\r\\n");
        assert_eq!(status, 200, "{body}");
        assert!(body.contains("class=\\"feedback\\""), "{body}");
        assert!(body.contains("name=\\"fox_name\\""), "{body}");
        assert!(body.contains("name=\\"note\\""), "{body}");
        assert!(body.contains("Send feedback"), "{body}");
        assert!(body.contains("no sign-in needed"), "{body}");
        assert!(body.contains("never posted on the wiki"), "{body}");""",
"""        // The Feedback page carries the form, and says plainly that
        // no sign-in is needed and notes are posted for everyone.
        let (status, body) = exchange(port, "GET /wiki/feedback HTTP/1.1\\r\\nHost: localhost\\r\\nConnection: close\\r\\n\\r\\n");
        assert_eq!(status, 200, "{body}");
        assert!(body.contains("class=\\"feedback\\""), "{body}");
        assert!(body.contains("name=\\"fox_name\\""), "{body}");
        assert!(body.contains("name=\\"note\\""), "{body}");
        assert!(body.contains("Send feedback"), "{body}");
        assert!(body.contains("no sign-in needed"), "{body}");
        assert!(body.contains("Notes are posted here for everyone to see"), "{body}");
        assert!(!body.contains("never posted on the wiki"), "{body}");
        // The forum list renders under the form; with no public
        // posts yet it carries the friendly first-note line.
        assert!(body.contains("What players are saying"), "{body}");
        assert!(body.contains("No notes yet — yours could be the first."), "{body}");""",
"T1 page copy")

# ---- T2: signed-out submit lands PUBLIC and shows in the list ----
rep(
"""        // A signed-out POST is no longer refused: the note lands
        // in the private feedback book as a PENDING scroll — held
        // for the team's read, displayed nowhere — and the answer
        // is the thank-you landing, never a raw error page.
        let form = "fox_name=Speedy+Fox&note=Loved+the+gravity+dial";
        let request = format!("POST /wiki/feedback/submit HTTP/1.1\\r\\nHost: localhost\\r\\nContent-Type: application/x-www-form-urlencoded\\r\\nContent-Length: {}\\r\\nConnection: close\\r\\n\\r\\n{form}", form.len());
        let (status, body) = exchange(port, &request);
        assert_eq!(status, 302, "{body}");
        assert!(body.contains("/wiki/feedback?sent=1"), "{body}");
        let book = String::from_utf8_lossy(&std::fs::read(&feedback_path).unwrap()).into_owned();
        assert!(book.contains("PENDING — sent without a sign-in"), "{book}");
        assert!(book.contains("Speedy Fox"), "{book}");
        assert!(book.contains("Loved the gravity dial"), "{book}");""",
"""        // A signed-out POST is no longer refused: the note lands
        // in the feedback book as a PUBLIC forum post with a zero
        // vote count, and the answer is the thank-you landing,
        // never a raw error page.
        let form = "fox_name=Speedy+Fox&note=Loved+the+gravity+dial";
        let request = format!("POST /wiki/feedback/submit HTTP/1.1\\r\\nHost: localhost\\r\\nContent-Type: application/x-www-form-urlencoded\\r\\nContent-Length: {}\\r\\nConnection: close\\r\\n\\r\\n{form}", form.len());
        let (status, body) = exchange(port, &request);
        assert_eq!(status, 302, "{body}");
        assert!(body.contains("/wiki/feedback?sent=1"), "{body}");
        let book = String::from_utf8_lossy(&std::fs::read(&feedback_path).unwrap()).into_owned();
        assert!(book.contains("PUBLIC\\nvotes: 0\\nSpeedy Fox\\n\\nLoved the gravity dial"), "{book}");
        assert!(!book.contains("PENDING"), "{book}");
        assert!(book.contains("Speedy Fox"), "{book}");
        assert!(book.contains("Loved the gravity dial"), "{book}");

        // And the poster can see what they added: the post is in
        // the rendered list, at zero votes, with an Upvote button.
        let (status, body) = exchange(port, "GET /wiki/feedback HTTP/1.1\\r\\nHost: localhost\\r\\nConnection: close\\r\\n\\r\\n");
        assert_eq!(status, 200, "{body}");
        assert!(body.contains("What players are saying"), "{body}");
        assert!(body.contains("Loved the gravity dial"), "{body}");
        assert!(body.contains("— Speedy Fox · ▲ 0"), "{body}");
        assert!(body.contains("action=\\"/wiki/feedback/upvote\\""), "{body}");""",
"T2 signed-out PUBLIC")

# ---- T3: signed-in submit is PUBLIC too; no PENDING anywhere ----
rep(
"""        let book = String::from_utf8_lossy(&std::fs::read(&feedback_path).unwrap()).into_owned();
        assert!(book.contains("Speedy Fox"), "{book}");
        assert!(book.contains("Loved the gravity dial"), "{book}");
        assert!(book.contains("the feedback book"), "the earlier scroll survives: {book}");
        // The signed-in note carries no PENDING mark: the count is
        // still the six unsigned notes from the lane checks above
        // (one Speedy Fox, five Busy Fox).
        assert_eq!(book.matches("PENDING — sent without a sign-in").count(), 6, "{book}");""",
"""        let book = String::from_utf8_lossy(&std::fs::read(&feedback_path).unwrap()).into_owned();
        assert!(book.contains("Speedy Fox"), "{book}");
        assert!(book.contains("Loved the gravity dial"), "{book}");
        assert!(book.contains("the feedback book"), "the earlier scroll survives: {book}");
        // Both lanes write the forum format now: every note in the
        // book is a PUBLIC post with votes: 0 (one Speedy Fox
        // unsigned, five Busy Fox, one Speedy Fox signed in), and
        // no PENDING mark remains anywhere.
        assert_eq!(book.matches("PUBLIC\\nvotes: 0").count(), 7, "{book}");
        assert_eq!(book.matches("PENDING").count(), 0, "{book}");""",
"T3 signed-in PUBLIC")

# ---- New forum test: projection exclusions, upvote, pull ----
rep(
"""    #[test]
    fn pending_feedback_limiter_bounds_per_sender_and_window() {""",
"""    #[test]
    fn feedback_forum_projection_upvote_and_pull() {
        // A fixture whose feedback book holds one scroll of every
        // kind: the home scroll, a pre-forum PENDING note, a plain
        // unflagged note, a PULLED post, and two PUBLIC posts.
        let dir = tempfile::tempdir().unwrap();
        std::fs::write(dir.path().join("real.phext"), b"hello-real-file-marker").unwrap();
        let mut fixture = MappedLattice::from_bytes(b"placeholder");
        let _ = fixture.write_scroll(
            parse_coordinate("1.1.1/1.1.1/1.1.1").unwrap(),
            "# Test Wiki\\n\\nWelcome, traveler.\\n\\n## Pages in this wiki\\n\\n- [Feedback](#1.1.1/1.1.3/1.1.1)\\n".to_string(),
        );
        let _ = fixture.write_scroll(
            parse_coordinate("1.1.1/1.1.3/1.1.1").unwrap(),
            "# Feedback\\n\\nLeave feedback and playtesting notes here, in your own words.\\n".to_string(),
        );
        std::fs::write(dir.path().join("wiki.phext"), fixture.to_phext_bytes()).unwrap();
        let mut fb = MappedLattice::from_bytes(b"placeholder");
        let seed: [(&str, &str); 6] = [
            ("1.1.1/1.1.1/1.1.1", "the feedback book\\n"),
            ("1.1.1/1.1.1/1.1.2", "PENDING — sent without a sign-in, waiting for a read\\nQuiet Fox\\n\\nsecret pending words\\n"),
            ("1.1.1/1.1.1/1.1.3", "PULLED\\nvotes: 4\\nPulled Fox\\n\\npulled away words\\n"),
            ("1.1.1/1.1.1/1.1.4", "PUBLIC\\nvotes: 2\\nFirst Fox\\n\\nOlder public note\\n"),
            ("1.1.1/1.1.1/1.1.5", "PUBLIC\\nvotes: 5\\nSecond Fox\\n\\nNewer public note\\n"),
            ("1.1.1/1.1.2/1.1.1", "Plain Fox\\n\\nplain unflagged words\\n"),
        ];
        for (coord, text) in seed {
            let _ = fb.write_scroll(parse_coordinate(coord).unwrap(), text.to_string());
        }
        let feedback_path = dir.path().join("feedback.phext");
        std::fs::write(&feedback_path, fb.to_phext_bytes()).unwrap();

        let phext = dir.path().join("real.phext");
        let listener = TcpListener::bind("127.0.0.1:0").unwrap();
        let port = listener.local_addr().unwrap().port();
        let lattice = MappedLattice::open(&phext).unwrap();
        let mut app = AppState::new(lattice, phext.to_string_lossy().to_string());
        app.phext_dir = Some(dir.path().to_string_lossy().to_string());
        let hosted = app.hosted_phext(EXAMPLE_WIKI_NAME).expect("wiki is hosted");
        let bytes = std::fs::read(&hosted).unwrap();
        app.example_wiki = Some(Arc::new(DemoCatalog::load_example_wiki(bytes)));
        app.private_books = vec!["feedback.phext".to_string()];
        let state = Arc::new(Mutex::new(app));
        let gate = Arc::new(Gate::new(Oauth::test_ready(), Editors::parse("")));
        let demo = Arc::new(DemoCatalog::load());
        std::thread::spawn(move || {
            for mut stream in listener.incoming().take(24).flatten() {
                handle_request(&mut stream, &state, &gate, &demo);
            }
        });

        // The list shows ONLY the PUBLIC posts, newest first, with
        // name, text and count. PENDING, PULLED, plain and home
        // scrolls never appear.
        let (status, body) = exchange(port, "GET /wiki/feedback HTTP/1.1\\r\\nHost: localhost\\r\\nConnection: close\\r\\n\\r\\n");
        assert_eq!(status, 200, "{body}");
        assert!(body.contains("What players are saying"), "{body}");
        let newer = body.find("Newer public note").expect("newer post listed");
        let older = body.find("Older public note").expect("older post listed");
        assert!(newer < older, "newest first: {body}");
        assert!(body.contains("— Second Fox · ▲ 5"), "{body}");
        assert!(body.contains("— First Fox · ▲ 2"), "{body}");
        assert!(!body.contains("secret pending words"), "{body}");
        assert!(!body.contains("pulled away words"), "{body}");
        assert!(!body.contains("plain unflagged words"), "{body}");
        assert!(!body.contains("You voted for this one"), "{body}");

        // First upvote (no cookie): the count moves and the
        // landing sets the nf_votes cookie naming the post.
        let form = "post=1.1.1%2F1.1.1%2F1.1.4";
        let request = format!("POST /wiki/feedback/upvote HTTP/1.1\\r\\nHost: localhost\\r\\nContent-Type: application/x-www-form-urlencoded\\r\\nContent-Length: {}\\r\\nConnection: close\\r\\n\\r\\n{form}", form.len());
        let (status, body) = exchange(port, &request);
        assert_eq!(status, 302, "{body}");
        assert!(body.contains("Set-Cookie: nf_votes=1.1.1/1.1.1/1.1.4"), "{body}");
        let book = String::from_utf8_lossy(&std::fs::read(&feedback_path).unwrap()).into_owned();
        assert!(book.contains("PUBLIC\\nvotes: 3\\nFirst Fox"), "{book}");

        // With the cookie, the page shows the voted state at ▲ 3.
        let (status, body) = exchange(port, "GET /wiki/feedback HTTP/1.1\\r\\nHost: localhost\\r\\nCookie: nf_votes=1.1.1/1.1.1/1.1.4\\r\\nConnection: close\\r\\n\\r\\n");
        assert_eq!(status, 200, "{body}");
        assert!(body.contains("— First Fox · ▲ 3"), "{body}");
        assert!(body.contains("You voted for this one"), "{body}");

        // A second upvote carrying the cookie writes nothing.
        let before = std::fs::read(&feedback_path).unwrap();
        let request = format!("POST /wiki/feedback/upvote HTTP/1.1\\r\\nHost: localhost\\r\\nCookie: nf_votes=1.1.1/1.1.1/1.1.4\\r\\nContent-Type: application/x-www-form-urlencoded\\r\\nContent-Length: {}\\r\\nConnection: close\\r\\n\\r\\n{form}", form.len());
        let (status, _) = exchange(port, &request);
        assert_eq!(status, 302);
        assert_eq!(std::fs::read(&feedback_path).unwrap(), before);

        // Votes for a PENDING or a PULLED coordinate write nothing.
        for target in ["1.1.1%2F1.1.1%2F1.1.2", "1.1.1%2F1.1.1%2F1.1.3"] {
            let form = format!("post={target}");
            let request = format!("POST /wiki/feedback/upvote HTTP/1.1\\r\\nHost: localhost\\r\\nContent-Type: application/x-www-form-urlencoded\\r\\nContent-Length: {}\\r\\nConnection: close\\r\\n\\r\\n{form}", form.len());
            let (status, _) = exchange(port, &request);
            assert_eq!(status, 302);
            assert_eq!(std::fs::read(&feedback_path).unwrap(), before);
        }

        // The pull: flipping the first line to PULLED removes the
        // post from the list; the scroll's other bytes stand.
        let flip = |path: &std::path::Path, coord: &str, from: &str, to: &str| {
            let mut lat = MappedLattice::open(path).unwrap();
            let c = parse_coordinate(coord).unwrap();
            let text = lat.read_scroll(&c).unwrap();
            assert!(text.starts_with(from), "{text}");
            let _ = lat.write_scroll(c, text.replacen(from, to, 1));
            lat.save().unwrap();
        };
        flip(&feedback_path, "1.1.1/1.1.1/1.1.5", "PUBLIC", "PULLED");
        let (status, body) = exchange(port, "GET /wiki/feedback HTTP/1.1\\r\\nHost: localhost\\r\\nConnection: close\\r\\n\\r\\n");
        assert_eq!(status, 200, "{body}");
        assert!(!body.contains("Newer public note"), "{body}");
        let book = String::from_utf8_lossy(&std::fs::read(&feedback_path).unwrap()).into_owned();
        assert!(book.contains("PULLED\\nvotes: 5\\nSecond Fox\\n\\nNewer public note"), "{book}");
        // Flip back: the post returns.
        flip(&feedback_path, "1.1.1/1.1.1/1.1.5", "PULLED", "PUBLIC");
        let (status, body) = exchange(port, "GET /wiki/feedback HTTP/1.1\\r\\nHost: localhost\\r\\nConnection: close\\r\\n\\r\\n");
        assert_eq!(status, 200, "{body}");
        assert!(body.contains("Newer public note"), "{body}");
    }

    #[test]
    fn pending_feedback_limiter_bounds_per_sender_and_window() {""",
"new forum test")

open(path, "w").write(src)
print("TEST PATCH COMPLETE")
