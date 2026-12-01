#!/usr/bin/env python3
"""Tests for the wiki SSO sign-in wiring (phext_edit.rs demo_tests)."""
import sys

EDIT = "/home/wbic16/phext-lattice-reader/src/bin/phext_edit.rs"


def swap(text, old, new, count, label):
    found = text.count(old)
    if found != count:
        print(f"ABORT {label}: expected {count} occurrence(s), found {found}")
        sys.exit(1)
    return text.replace(old, new)


src = open(EDIT).read()

unit_tests = '''
    #[test]
    fn reader_signin_href_prefers_the_sso_handoff() {
        assert_eq!(
            reader_signin_href(Some("https://phext.tech/api/auth/sso/novafoxwiki"), "wiki"),
            "https://phext.tech/api/auth/sso/novafoxwiki?return=/wiki/"
        );
        assert_eq!(reader_signin_href(None, "wiki"), "/wiki/?edit=1");
    }

    #[test]
    fn consumer_index_page_signin_points_at_the_handoff() {
        let gate = Gate::new(Oauth::test_consumer(), Editors::parse("google:1"));
        let page = index_page(&gate, &HashMap::new());
        assert!(page.contains("href=\\"https://phext.tech/api/auth/sso/novafoxwiki?return=/wiki/\\""));
        assert!(page.contains("href=\\"https://phext.tech/api/auth/sso/novafoxwiki?return=/\\""));
        assert!(!page.contains("href=\\"/api/auth/google?next="));
        assert!(!page.contains("href=\\"/api/auth/github?next="));
        assert!(!page.contains("href=\\"/api/auth/x?next="));
    }

    #[test]
    fn non_consumer_shell_is_served_unchanged() {
        // test_ready is not a consumer: the rewrite must not fire.
        let page = index_page(&locked_gate(), &HashMap::new());
        assert!(page.contains("Sign in with Google"));
        assert!(!page.contains("api/auth/sso/novafoxwiki"));
    }
'''
anchor1 = '        assert!(!page.contains("use an access token"));\n    }\n'
src = swap(src, anchor1, anchor1 + unit_tests, 1, "unit tests insertion")

integration = '''
    #[test]
    fn sso_consumer_wiki_signin_points_at_the_handoff() {
        let dir = tempfile::tempdir().unwrap();
        std::fs::write(dir.path().join("real.phext"), b"hello-real-file-marker").unwrap();
        let mut fixture = MappedLattice::from_bytes(b"example wiki home scroll");
        let second = parse_coordinate("1.1.1/1.1.1/1.1.2").expect("coord parses");
        let _ = fixture.write_scroll(second, "second scroll about oak trees".to_string());
        std::fs::write(dir.path().join("wiki.phext"), fixture.to_phext_bytes()).unwrap();

        let phext = dir.path().join("real.phext");
        let listener = TcpListener::bind("127.0.0.1:0").unwrap();
        let port = listener.local_addr().unwrap().port();
        let lattice = MappedLattice::open(&phext).unwrap();
        let mut app = AppState::new(lattice, phext.to_string_lossy().to_string());
        app.phext_dir = Some(dir.path().to_string_lossy().to_string());
        let hosted = app.hosted_phext(EXAMPLE_WIKI_NAME).expect("wiki is hosted");
        let bytes = std::fs::read(&hosted).unwrap();
        app.example_wiki = Some(Arc::new(DemoCatalog::load_example_wiki(bytes)));
        let state = Arc::new(Mutex::new(app));
        let gate = Arc::new(Gate::new(Oauth::test_consumer(), Editors::parse("google:1")));
        let demo = Arc::new(DemoCatalog::load());
        std::thread::spawn(move || {
            for mut stream in listener.incoming().take(4).flatten() {
                handle_request(&mut stream, &state, &gate, &demo);
            }
        });

        // The reader's Sign in goes straight at the handoff.
        let (status, body) = exchange(port, "GET /wiki/ HTTP/1.1\\r\\nHost: localhost\\r\\nConnection: close\\r\\n\\r\\n");
        assert_eq!(status, 200, "{body}");
        assert!(
            body.contains("href=\\"https://phext.tech/api/auth/sso/novafoxwiki?return=/wiki/\\""),
            "{body}"
        );

        // The shell behind ?edit carries the same door, and none of
        // the dead local provider links.
        let (status, body) = exchange(port, "GET /wiki/?edit=1 HTTP/1.1\\r\\nHost: localhost\\r\\nConnection: close\\r\\n\\r\\n");
        assert_eq!(status, 200, "{body}");
        assert!(body.contains("Sign in with phext.tech"), "{body}");
        assert!(!body.contains("href=\\"/api/auth/google?next="), "{body}");
        assert!(!body.contains("href=\\"/api/auth/github?next="), "{body}");
        assert!(!body.contains("href=\\"/api/auth/x?next="), "{body}");
    }

'''
anchor2 = "    #[test]\n    fn reader_markdown_renders_the_wiki_subset() {"
src = swap(src, anchor2, integration + anchor2, 1, "integration test insertion")

open(EDIT, "w").write(src)
print("test edits applied")
