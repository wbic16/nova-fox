#!/bin/bash
set -eu
python3 - <<'EOF'
path = "/home/wbic16/wiki-repair-app/src/bin/phext_edit.rs"
src = open(path).read()
old = """        Some(session) => ReaderView {
            signed_in: true,
            can_edit: gate.is_editor(&session),
            csrf: session.csrf.clone(),
            sent,
            notice,
        },"""
new = """        Some(session) => ReaderView {
            signed_in: true,
            can_edit: gate.is_editor(&session),
            csrf: session.csrf.clone(),
            sent,
            notice,
            ..ReaderView::default()
        },"""
assert src.count(old) == 1
open(path, "w").write(src.replace(old, new))
print("fix applied")
EOF
cd ~/wiki-repair-app
cargo test --bin phext-edit 2>&1 | tail -12
cargo build --release --bin phext-edit 2>&1 | tail -3
sha256sum target/release/phext-edit
echo "HUB FIX+BUILD DONE"
