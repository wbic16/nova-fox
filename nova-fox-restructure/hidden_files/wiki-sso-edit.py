#!/usr/bin/env python3
"""Wiki SSO sign-in wiring edits for phext_edit.rs + oauth.rs.
Every replacement must match exactly the stated number of times or the
script aborts without writing."""
import sys

EDIT = "/home/wbic16/phext-lattice-reader/src/bin/phext_edit.rs"
OAUTH = "/home/wbic16/phext-lattice-reader/src/oauth.rs"


def swap(text, old, new, count, label):
    found = text.count(old)
    if found != count:
        print(f"ABORT {label}: expected {count} occurrence(s), found {found}")
        sys.exit(1)
    return text.replace(old, new)


src = open(EDIT).read()

# ── 1. The reader route hands reader_page the sign-in href ──────────
src = swap(
    src,
    "                let page = reader_page(&catalog, &link.name, coord);",
    "                let signin = reader_signin_href(\n"
    "                    gate.oauth().sso_consumer_endpoint().as_deref(),\n"
    "                    &link.name,\n"
    "                );\n"
    "                let page = reader_page(&catalog, &link.name, coord, &signin);",
    1,
    "reader route call",
)

# ── 2. reader_page takes the href; the template uses it ─────────────
src = swap(
    src,
    "fn reader_page(catalog: &DemoCatalog, book: &str, coord: libphext::phext::Coordinate) -> String {",
    "fn reader_page(\n"
    "    catalog: &DemoCatalog,\n"
    "    book: &str,\n"
    "    coord: libphext::phext::Coordinate,\n"
    "    signin_href: &str,\n"
    ") -> String {",
    1,
    "reader_page signature",
)
src = swap(
    src,
    "    let site = html_escape(&site_title);\n",
    "    let site = html_escape(&site_title);\n    let signin = html_escape(signin_href);\n",
    1,
    "reader_page signin local",
)
src = swap(
    src,
    '<a class="signin" href="/{book}/?edit=1">Sign in</a>',
    '<a class="signin" href="{signin}">Sign in</a>',
    1,
    "reader template anchor",
)

# ── 3. Helpers: reader_signin_href + sso_signin_rewrite ─────────────
helpers = '''
/// Where the reader's Sign in link leads. On an SSO consumer the
/// handoff is the sign-in: the provider's endpoint for this
/// instance's audience, with the book as the return \u2014 the same
/// shape the private-book gate redirects through. Any other
/// instance keeps the editor shell's own sign-in surface at
/// `?edit`.
fn reader_signin_href(endpoint: Option<&str>, book: &str) -> String {
    match endpoint {
        Some(endpoint) => format!("{endpoint}?return=/{book}/"),
        None => format!("/{book}/?edit=1"),
    }
}

/// The shell's static sign-in links name this instance's own
/// provider endpoints. On an SSO consumer none of those providers
/// is configured \u2014 the links are dead ends ("Sign-in is not set
/// up yet") \u2014 so at serve time the static spans (the demo and
/// wiki banners, the intro's provider row) are replaced by the one
/// working door: the provider handoff the session view advertises.
/// The shell script rebuilds the intro's provider row from the
/// session on load either way; this governs the first paint and
/// the no-script reader. A non-consumer's page is served
/// byte-for-byte as before.
fn sso_signin_rewrite<'a>(html: Cow<'a, str>, endpoint: Option<&str>) -> Cow<'a, str> {
    let Some(endpoint) = endpoint else {
        return html;
    };
    let wiki = format!("<a href=\\"{endpoint}?return=/wiki/\\">Sign in with phext.tech</a>");
    let root = format!("<a href=\\"{endpoint}?return=/\\">Sign in with phext.tech</a>");
    let root_btn =
        format!("<a class=\\"auth-btn\\" href=\\"{endpoint}?return=/\\">Sign in with phext.tech</a>");
    Cow::Owned(
        html.replace(
            "<a href=\\"/api/auth/google?next=%2Fwiki%2F\\">Google</a>\\n    <a href=\\"/api/auth/github?next=%2Fwiki%2F\\">GitHub</a>\\n    <a href=\\"/api/auth/x?next=%2Fwiki%2F\\">X</a>",
            &wiki,
        )
        .replace(
            "<a href=\\"/api/auth/google?next=%2F\\">Google</a>\\n    <a href=\\"/api/auth/github?next=%2F\\">GitHub</a>",
            &root,
        )
        .replace(
            "<a class=\\"auth-btn\\" data-provider=\\"google\\" href=\\"/api/auth/google?next=%2F\\">Sign in with Google</a>\\n      <a class=\\"auth-btn\\" data-provider=\\"github\\" href=\\"/api/auth/github?next=%2F\\">Sign in with GitHub</a>\\n      <a class=\\"auth-btn\\" data-provider=\\"x\\" href=\\"/api/auth/x?next=%2F\\">Sign in with X</a>",
            &root_btn,
        ),
    )
}

'''
anchor = "fn reader_pages(catalog: &DemoCatalog) -> Vec<ReaderPage> {"
src = swap(src, anchor, helpers + anchor, 1, "helpers insertion")

# ── 4. index_page applies the rewrite ────────────────────────────────
src = swap(
    src,
    """fn index_page(gate: &Gate, headers: &HashMap<String, String>) -> Cow<'static, str> {
    if show_signed_out_gate(gate, headers) {
        Cow::Borrowed(INDEX_HTML)
    } else {
        Cow::Owned(INDEX_HTML.replacen(GATE_OPEN, GATE_SHUT, 1))
    }
}""",
    """fn index_page(gate: &Gate, headers: &HashMap<String, String>) -> Cow<'static, str> {
    let page = if show_signed_out_gate(gate, headers) {
        Cow::Borrowed(INDEX_HTML)
    } else {
        Cow::Owned(INDEX_HTML.replacen(GATE_OPEN, GATE_SHUT, 1))
    };
    sso_signin_rewrite(page, gate.oauth().sso_consumer_endpoint().as_deref())
}""",
    1,
    "index_page rewrite",
)

# ── 5. The /<name>/ shell serve applies the rewrite ─────────────────
src = swap(
    src,
    "        let page = render_page(INDEX_HTML);",
    "        let page = sso_signin_rewrite(\n"
    "            render_page(INDEX_HTML),\n"
    "            gate.oauth().sso_consumer_endpoint().as_deref(),\n"
    "        );",
    1,
    "phext_link shell serve",
)

# ── 6. Existing reader integration test pins the fallback href ──────
src = swap(
    src,
    """        assert!(body.contains("example wiki home scroll"), "{body}");
        assert!(!body.contains("startWiki"), "reader carries no editor boot: {body}");""",
    """        assert!(body.contains("example wiki home scroll"), "{body}");
        // No SSO consumer configured on this gate: Sign in keeps
        // the shell's own door.
        assert!(body.contains("href=\\"/wiki/?edit=1\\""), "{body}");
        assert!(!body.contains("startWiki"), "reader carries no editor boot: {body}");""",
    1,
    "reader fallback href assertion",
)

open(EDIT, "w").write(src)
print("phext_edit.rs edits applied")

# ── 7. oauth.rs: a public consumer test constructor ─────────────────
o = open(OAUTH).read()
test_consumer = '''
    /// An SSO consumer with no provider keys of its own: the
    /// production phext.tech as provider, `novafoxwiki` as the
    /// audience \u2014 the Nova Fox wiki's shape, for tests in the
    /// binaries that serve it.
    pub fn test_consumer() -> Self {
        Self::from_parts(
            "http://127.0.0.1:8080",
            "test-session-secret-must-be-32chars",
            true,
            "",
            "",
            "",
            "",
            "",
            "",
            "test-sso-secret-must-be-32-chars-minimum",
            "",
            "",
            "",
            "",
            "",
            "",
            false,
            "",
            "https://phext.tech",
            "novafoxwiki",
            Arc::new(ScriptedSource),
        )
    }
'''
anchor2 = "    pub fn closed() -> Self {"
o = swap(o, anchor2, test_consumer + "\n" + anchor2, 1, "test_consumer insertion")
open(OAUTH, "w").write(o)
print("oauth.rs edits applied")
