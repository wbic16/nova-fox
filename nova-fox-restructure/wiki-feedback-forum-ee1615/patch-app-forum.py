#!/usr/bin/env python3
# EE 1616 forum build: patch phext_edit.rs (at d81a7c3) per DESIGN.md.
# Every replacement is exact-match and asserted to occur exactly once.
import sys

path = sys.argv[1]
src = open(path).read()

def rep(old, new, label):
    global src
    n = src.count(old)
    assert n == 1, f"{label}: expected 1 occurrence, found {n}"
    src = src.replace(old, new)
    print(f"ok: {label}")

# ---- 1. ReaderView gains the forum projection + voted set ----
rep(
"""#[derive(Default)]
struct ReaderView {
    signed_in: bool,
    can_edit: bool,
    csrf: String,
    sent: bool,
    notice: Option<&'static str>,
}""",
"""#[derive(Default)]
struct ReaderView {
    signed_in: bool,
    can_edit: bool,
    csrf: String,
    sent: bool,
    notice: Option<&'static str>,
    /// The Feedback page's public posts (newest first), projected
    /// from the feedback book at render time by the call sites —
    /// only scrolls whose first line is exactly `PUBLIC` ever
    /// appear here (see `feedback_public_posts`).
    feedback_posts: Vec<FeedbackPost>,
    /// Coordinate strings this visitor has already voted for,
    /// from the `nf_votes` cookie.
    voted: Vec<String>,
}

/// One public feedback post, projected from one feedback-book
/// scroll whose first line is exactly `PUBLIC`.
struct FeedbackPost {
    coord: libphext::phext::Coordinate,
    name: String,
    note: String,
    votes: u64,
}""",
"ReaderView + FeedbackPost")

# ---- 2. feedback_form_html: banner, plain line, post list ----
rep(
"""    if view.sent {
        out.push_str("<p class=\\"thanks\\"><strong>Thank you!</strong> Your note is in the feedback book — we read every one.</p>\\n");
    }""",
"""    if view.sent {
        out.push_str("<p class=\\"thanks\\"><strong>Thank you!</strong> Your note is posted below — everyone can see it, and players can vote for the notes they like best.</p>\\n");
    }""",
"sent banner")

rep(
"""    out.push_str("<p>Leave a note for the fox team — no sign-in needed. Your note goes to the team only; it is never posted on the wiki.</p>\\n");""",
"""    out.push_str("<p>Leave a note for the fox team — no sign-in needed. Notes are posted here for everyone to see. Please keep them kind and about the game.</p>\\n");""",
"plain line")

rep(
"""{csrf}<p><button type="submit">Send feedback</button></p>
</form>
"##
    ));
    out
}""",
"""{csrf}<p><button type="submit">Send feedback</button></p>
</form>
"##
    ));
    // The public list: every post the projection brought in,
    // newest first, with its count and either an Upvote button or
    // the word that this visitor already voted for it.
    out.push_str("<h2>What players are saying</h2>\\n");
    if view.feedback_posts.is_empty() {
        out.push_str("<p>No notes yet — yours could be the first.</p>\\n");
    }
    for post in &view.feedback_posts {
        let coord = post.coord.to_string();
        let note = html_escape(&post.note).replace('\\n', "<br>");
        let name = html_escape(&post.name);
        out.push_str(&format!("<div class=\\"feedback-post\\">\\n<p>{note}</p>\\n<p>— {name} · ▲ {}</p>\\n", post.votes));
        if view.voted.iter().any(|c| c == &coord) {
            out.push_str("<p>You voted for this one</p>\\n");
        } else {
            out.push_str(&format!(
                "<form class=\\"upvote\\" action=\\"/{book}/feedback/upvote\\" method=\\"post\\"><input type=\\"hidden\\" name=\\"post\\" value=\\"{coord}\\"><p><button type=\\"submit\\">Upvote</button></p></form>\\n"
            ));
        }
        out.push_str("</div>\\n");
    }
    out
}""",
"post list render")

# ---- 3. Projection + cookie helpers (insert before append_feedback_note) ----
rep(
"""/// Append one feedback note as a new scroll of the feedback book:""",
"""/// The feedback book's public posts, projected at render time:
/// a scroll appears ONLY if its first line is exactly `PUBLIC`.
/// Everything else — pre-forum PENDING scrolls, PULLED posts, the
/// book's home scroll, any plain unflagged scroll — stays private
/// by construction. Post format (see `append_feedback_note`):
/// line 1 `PUBLIC`, line 2 `votes: N`, line 3 the fox name, a
/// blank line, then the note. Returned newest first (append order
/// is coordinate order, so: coordinate order, reversed).
fn feedback_public_posts(path: &std::path::Path) -> Vec<FeedbackPost> {
    let Ok(lattice) = MappedLattice::open(path) else {
        return Vec::new();
    };
    let mut coords = lattice.populated_coordinates();
    coords.sort();
    let mut posts = Vec::new();
    for coord in coords {
        let text = lattice.read_scroll(&coord).unwrap_or_default();
        let mut lines = text.lines();
        if lines.next() != Some("PUBLIC") {
            continue;
        }
        let votes = lines
            .next()
            .and_then(|line| line.strip_prefix("votes: "))
            .and_then(|n| n.trim().parse::<u64>().ok())
            .unwrap_or(0);
        let name = lines.next().unwrap_or_default().to_string();
        let rest: Vec<&str> = lines.collect();
        let note = rest.join("\\n").trim().to_string();
        posts.push(FeedbackPost { coord, name, note, votes });
    }
    posts.reverse();
    posts
}

/// The coordinates this visitor has voted for, from the `nf_votes`
/// cookie (comma-joined coordinate strings). No generic cookie
/// reader exists in the reader code; this small one reads only
/// this cookie from the `Cookie` header.
fn voted_coords(headers: &HashMap<String, String>) -> Vec<String> {
    let Some(cookie) = headers.get("cookie") else {
        return Vec::new();
    };
    for part in cookie.split(';') {
        if let Some(value) = part.trim().strip_prefix("nf_votes=") {
            return value.split(',').filter(|s| !s.is_empty()).map(|s| s.to_string()).collect();
        }
    }
    Vec::new()
}

/// Fill a reader view with the Feedback page's post list and this
/// visitor's voted set, reading the hosted feedback book the same
/// way `submit_feedback` resolves it. Only the Feedback page's
/// renders call this, so only that page pays the read.
fn fill_feedback_view(view: &mut ReaderView, state: &Arc<Mutex<AppState>>, headers: &HashMap<String, String>) {
    let target = {
        let st = state.lock().unwrap();
        if st.is_private_name("feedback") {
            st.hosted_phext("feedback")
        } else {
            None
        }
    };
    if let Some(path) = target {
        view.feedback_posts = feedback_public_posts(&path);
    }
    view.voted = voted_coords(headers);
}

/// Append one feedback note as a new scroll of the feedback book:""",
"projection + cookie helpers")

# ---- 4. append_feedback_note writes the PUBLIC forum format ----
rep(
"""/// Append one feedback note as a new scroll of the feedback book:
/// the first free scroll address from the book's start, holding
/// the fox name, a blank line, and the note. A pending note (sent
/// without a sign-in) carries a PENDING first line saying so, so
/// the team's read tells the two lanes apart at a glance. The
/// book file is opened, written, and saved through the same
/// MappedLattice the editor saves with.
fn append_feedback_note(path: &std::path::Path, name: &str, note: &str, pending: bool) -> Result<libphext::phext::Coordinate, String> {""",
"""/// Append one feedback note as a new scroll of the feedback book:
/// the first free scroll address from the book's start. Every new
/// note, from either lane, is a forum post: first line `PUBLIC`
/// (the public flag — the operator flips it to `PULLED` to take
/// the post off the page), second line `votes: 0` (written only
/// by the server), then the fox name, a blank line, and the note.
/// The book file is opened, written, and saved through the same
/// MappedLattice the editor saves with.
fn append_feedback_note(path: &std::path::Path, name: &str, note: &str) -> Result<libphext::phext::Coordinate, String> {""",
"append doc+sig")

rep(
"""    let text = if pending {
        format!("PENDING — sent without a sign-in, waiting for a read\\n{name}\\n\\n{note}\\n")
    } else {
        format!("{name}\\n\\n{note}\\n")
    };""",
"""    let text = format!("PUBLIC\\nvotes: 0\\n{name}\\n\\n{note}\\n");""",
"append format")

rep(
"""            match append_feedback_note(&target, &name, &note, false) {""",
"""            match append_feedback_note(&target, &name, &note) {""",
"signed-in caller")

rep(
"""            match append_feedback_note(&target, &name, &note, true) {""",
"""            match append_feedback_note(&target, &name, &note) {""",
"signed-out caller")

# ---- 5. Upvote handler (insert before handle_reader_routes doc comment) ----
rep(
"""/// The reader's friendly addresses: `/<book>/<slug>` pages, the""",
"""/// POST /wiki/feedback/upvote — one vote for one public post.
/// The form field `post` names the post's coordinate. One vote
/// per visitor per post, kept in the `nf_votes` cookie (no
/// account): if the cookie already holds the coordinate, or the
/// scroll is missing or not `PUBLIC`, nothing is written and no
/// cookie is set — the visitor just lands back on the Feedback
/// page. Otherwise the scroll's `votes:` line alone is rewritten
/// in place, and the landing carries the updated cookie.
fn upvote_feedback(
    stream: &mut std::net::TcpStream,
    reader: &mut BufReader<std::net::TcpStream>,
    headers: &HashMap<String, String>,
    state: &Arc<Mutex<AppState>>,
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
    let coord = form.get("post").and_then(|s| parse_coordinate(s));
    let Some(coord) = coord else {
        send_redirect(stream, "/wiki/feedback", headers);
        return;
    };
    let coord_key = coord.to_string();
    let mut voted = voted_coords(headers);
    if voted.iter().any(|c| c == &coord_key) {
        send_redirect(stream, "/wiki/feedback", headers);
        return;
    }
    let counted = (|| -> Option<()> {
        let mut lattice = MappedLattice::open(&target).ok()?;
        let text = lattice.read_scroll(&coord)?;
        let mut lines: Vec<String> = text.lines().map(|s| s.to_string()).collect();
        if lines.first().map(|s| s.as_str()) != Some("PUBLIC") {
            return None;
        }
        let votes: u64 = lines
            .get(1)
            .and_then(|line| line.strip_prefix("votes: "))
            .and_then(|n| n.trim().parse().ok())
            .unwrap_or(0);
        if lines.len() < 2 {
            lines.push(format!("votes: {}", votes + 1));
        } else {
            lines[1] = format!("votes: {}", votes + 1);
        }
        let mut new_text = lines.join("\\n");
        if text.ends_with('\\n') {
            new_text.push('\\n');
        }
        if !lattice.write_scroll(coord, new_text) {
            return None;
        }
        lattice.save().ok()?;
        Some(())
    })();
    match counted {
        Some(()) => {
            voted.push(coord_key);
            let cookie = format!("nf_votes={}; Path=/wiki; Max-Age=31536000; SameSite=Lax", voted.join(","));
            send_redirect_extra(stream, "/wiki/feedback", headers, &[("Set-Cookie", cookie.as_str())]);
        }
        None => send_redirect(stream, "/wiki/feedback", headers),
    }
}

/// The reader's friendly addresses: `/<book>/<slug>` pages, the""",
"upvote handler")

# ---- 6. Route the upvote beside submit ----
rep(
"""    if segments.first().copied() == Some(EXAMPLE_WIKI_NAME)
        && method == "POST"
        && (segments.as_slice() == [EXAMPLE_WIKI_NAME, "feedback", "submit"]
            || segments.as_slice() == [EXAMPLE_WIKI_NAME, "feedback"])
    {
        submit_feedback(stream, reader, headers, state, gate);
        return true;
    }""",
"""    if segments.first().copied() == Some(EXAMPLE_WIKI_NAME)
        && method == "POST"
        && (segments.as_slice() == [EXAMPLE_WIKI_NAME, "feedback", "submit"]
            || segments.as_slice() == [EXAMPLE_WIKI_NAME, "feedback"])
    {
        submit_feedback(stream, reader, headers, state, gate);
        return true;
    }
    // The upvote is three segments deep too, beside the submit.
    if segments.first().copied() == Some(EXAMPLE_WIKI_NAME)
        && method == "POST"
        && segments.as_slice() == [EXAMPLE_WIKI_NAME, "feedback", "upvote"]
    {
        upvote_feedback(stream, reader, headers, state);
        return true;
    }""",
"upvote route")

# ---- 7. Slug-route call site fills the view for the Feedback page ----
rep(
"""    } else {
        let pages = reader_pages(&catalog);
        pages
            .iter()
            .find(|p| p.slug == tail)
            .map(|p| reader_page(&catalog, book, p.coord, &view))
    };""",
"""    } else {
        let pages = reader_pages(&catalog);
        pages.iter().find(|p| p.slug == tail).map(|p| {
            if p.slug == "feedback" {
                let mut view = view;
                fill_feedback_view(&mut view, state, headers);
                reader_page(&catalog, book, p.coord, &view)
            } else {
                reader_page(&catalog, book, p.coord, &view)
            }
        })
    };""",
"slug call site")

# ---- 8. Dual-serve call site fills the view for the Feedback page ----
rep(
"""                let view = reader_view(gate, &headers, query_param(&path, "sent").as_deref() == Some("1"), feedback_notice(&path));
                let page = reader_page(&catalog, &link.name, coord, &view);""",
"""                let mut view = reader_view(gate, &headers, query_param(&path, "sent").as_deref() == Some("1"), feedback_notice(&path));
                if reader_pages(&catalog).iter().any(|p| p.coord == coord && p.slug == "feedback") {
                    fill_feedback_view(&mut view, state, &headers);
                }
                let page = reader_page(&catalog, &link.name, coord, &view);""",
"dual-serve call site")

# ---- 9. send_redirect_extra beside send_redirect ----
rep(
"""fn get_flag(args: &[String], flag: &str) -> Option<String> {""",
"""/// `send_redirect` plus caller-supplied extra headers (the
/// upvote landing's `Set-Cookie` rides this way).
fn send_redirect_extra(
    stream: &mut std::net::TcpStream,
    location: &str,
    headers: &HashMap<String, String>,
    extra_headers: &[(&str, &str)],
) {
    let https = forwarded_https(headers);
    let extra = extra_headers
        .iter()
        .map(|(name, value)| format!("{name}: {value}\\r\\n"))
        .collect::<String>();
    let body = format!("Redirecting to {location}\\n");
    let head = format!(
        "HTTP/1.1 302 Found\\r\\nLocation: {location}\\r\\nContent-Type: text/plain; charset=utf-8\\r\\nContent-Length: {}\\r\\nCache-Control: no-store\\r\\n{extra}Connection: close\\r\\n{}\\r\\n",
        body.len(),
        security_header_block(https)
    );
    let _ = stream.write_all(head.as_bytes());
    let _ = stream.write_all(body.as_bytes());
    let _ = stream.flush();
}

fn get_flag(args: &[String], flag: &str) -> Option<String> {""",
"send_redirect_extra")

open(path, "w").write(src)
print("PATCH COMPLETE")
