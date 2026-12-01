#!/bin/bash
# Read-only recon on hub, EE1615/1616. Writes ~/recon-ee1615-out.txt and pulls books to ~/recon-ee1615/
set -u
OUT=~/recon-ee1615-out.txt
exec > "$OUT" 2>&1
echo "=== date / EE ==="
date -u; date +%s
echo "=== app git ==="
cd ~/wiki-repair-app || exit 1
git branch --show-current
git status --short | head -n 50
git log --oneline -10
git remote -v | head
echo "=== app files ==="
ls -la src/bin/
wc -l src/bin/phext_edit.rs
ls tests 2>/dev/null; find . -maxdepth 2 -name '*test*' -not -path './target/*' | head -n 50
grep -rn "mod tests" src/bin/phext_edit.rs | head
echo "=== grep keywords in phext_edit.rs ==="
grep -n -E "submit_feedback|append_feedback_note|feedback_form_html|struct ReaderView|ReaderView|reader_page|handle_reader_routes|struct AppState|PendingFeedbackLimiter|hosted_phext|is_private_name|example_wiki|DemoCatalog|reader_fragment_url|Set-Cookie|[Cc]ookie|feedback|sent|notice|PENDING|website|upvote" src/bin/phext_edit.rs | head -n 600
echo "=== wikibox repo ==="
cd ~/wikibox-repo || exit 1
git branch --show-current
git status --short | head -n 50
git log --oneline -5
ls -R nova-fox | head -n 200
wc -l nova-fox/build-wiki.py
grep -n -E "feedback|Feedback|FEEDBACK" nova-fox/build-wiki.py | head -n 200
echo "=== live books pull (read-only scp from awsbox) ==="
mkdir -p ~/recon-ee1615
A=wbic16@100.78.221.38
scp -o BatchMode=yes -o ConnectTimeout=20 $A:/home/wbic16/nova-fox-wiki/data/wiki.phext ~/recon-ee1615/wiki.phext && echo wiki pulled
scp -o BatchMode=yes -o ConnectTimeout=20 $A:/home/wbic16/nova-fox-wiki/data/feedback.phext ~/recon-ee1615/feedback.phext && echo feedback pulled
ls -l ~/recon-ee1615/
sha256sum ~/recon-ee1615/*.phext
echo "=== DONE ==="
