#!/bin/bash
# Recon 2 EE 1543 — ReaderView, AppState, form call sites, tests. Runs ON the hub.
set -u
cd ~/wiki-repair-app || exit 1
F=src/bin/phext_edit.rs
echo "== key symbols =="
grep -n "struct ReaderView\|fn reader_view\|struct AppState\|feedback_form_html\|fn reader_page\|x-forwarded-for\|X-Forwarded-For\|peer_addr" $F | head -30
echo "== AppState constructors =="
grep -n "AppState {" $F | head
echo "== tests mentioning feedback =="
grep -n "fn .*feedback\|fn .*submit" $F | head
