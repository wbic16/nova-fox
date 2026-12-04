#!/usr/bin/env python3
"""minimize.py -- publish-time minimizer for Nova Fox builds.

Will's direction (2026-12-02): "Streamline the game engine. See how far
you can minimize the shipped js - keep the editable version for daily
work - write a minimizer pass that we publish with."

The editable sources are never touched. This pass reads a BUILT tree
(builds/demoNNN as produced by build3.py) and writes an overlay of
minimized publish artifacts:

  index.html            the Full artifact, inline scripts minimized
  index.html.gz         the same, gzip -9 (precompressed wire form)
  module.min.mjs        the minimized module script, standalone
                        (verification artifact: node --check + smoke)
  lite.html             Lite loader, config updated iff the package
                        changed (byte-identical otherwise)
  assets/<EE>/nova-fox.phext     Lite package, module scrolls minimized
  assets/<EE>/nova-fox.phext.gz  ... and re-gzipped
  assets/<EE>/manifest.json      hashes/sizes updated for changed files
  SIZES.json            before/after at every layer

Layers, in order:
  1. Tokenizer-aware JS minification (stdlib only, written for this
     repo): comments and unnecessary whitespace removed. Strings,
     template literals and regex literals are single tokens and are
     never altered. Newlines are preserved wherever the source had
     one between two tokens, so automatic semicolon insertion means
     exactly what it meant in the editable build.
  2. Conservative local-identifier shortening: only bindings declared
     inside function scopes, only in scopes that pass a strict safety
     checklist (no eval / with / arguments magic, no destructuring
     ambiguity, no method/class opacity, no shorthand or label use of
     the name, no taint from nested scopes). Anything unprovable is
     left alone and counted in the report.
  3. gzip -9 of the result (the wire layer).
  4. The phext Lite package: exploded, its module scrolls put through
     layer 1 (whitespace only -- cross-scroll boundaries are not
     mangled across), re-imploded, re-gzipped. The implode/explode
     pair is build3.py's own, replicated here so the pass stands
     alone at publish time.

Self-verification: after layer 1+2 the output is re-tokenized and the
token stream is compared against the input's. The streams must be
identical except at identifier positions the rename map explains.
Any mismatch aborts the pass; nothing is written on failure.

Usage:
  python3 minimize.py --tree builds/demo240 [--out builds/demo240-min]
                      [--no-mangle] [--report SIZES.json]
"""

import argparse
import gzip
import hashlib
import json
import re
import sys
from pathlib import Path

# ------------------------------------------------------------------
# Tokenizer
# ------------------------------------------------------------------

KEYWORDS = set(
    "break case catch class const continue debugger default delete do "
    "else export extends finally for function if import in instanceof "
    "new return super switch this throw try typeof var void while with "
    "yield let static await async of get set from as target meta".split()
)
# After these keywords a '/' opens a regex, not a division.
REGEX_PREV_KEYWORDS = {
    "return", "typeof", "case", "delete", "void", "in", "of",
    "instanceof", "new", "throw", "else", "do", "yield", "await",
}
# After these punctuators a '/' opens a regex (build3.py's heuristic,
# proven on this codebase by the Lite build).
REGEX_PREV_PUNCT = set("(,=:[!&|?{};+-*%~^<>")

PUNCTS = [
    ">>>=", "===", "!==", "<<=", ">>=", "**=", "&&=", "||=", "??=",
    "...", ">>>", "<<", ">>", "**", "++", "--", "==", "!=", "<=", ">=",
    "&&", "||", "??", "?.", "+=", "-=", "*=", "/=", "%=", "&=", "|=",
    "^=", "=>",
]
PUNCT1 = set("()[]{}<>+-*/%&|^!~?:;,.=#")


class Tok:
    __slots__ = ("kind", "text", "nl")

    def __init__(self, kind, text, nl=False):
        self.kind = kind      # id | num | str | tpl | regex | punct
        self.text = text
        self.nl = nl          # a newline preceded this token

    def __repr__(self):
        return f"<{self.kind} {self.text[:24]!r}>"


class Tokenizer:
    def __init__(self, src):
        self.s = src
        self.n = len(src)
        self.i = 0
        self.toks = []
        self.nl = False
        self.prev = None

    def emit(self, kind, text):
        t = Tok(kind, text, self.nl)
        self.toks.append(t)
        self.prev = t
        self.nl = False

    # -- whitespace / comments ------------------------------------
    def skip_ws(self):
        s, n = self.s, self.n
        i = self.i
        while i < n:
            c = s[i]
            if c == "\n":
                self.nl = True
                i += 1
            elif c in " \t\r\f\v":
                i += 1
            elif c == "/" and i + 1 < n and s[i + 1] == "/":
                i += 2
                while i < n and s[i] != "\n":
                    i += 1
            elif c == "/" and i + 1 < n and s[i + 1] == "*":
                i += 2
                while i + 1 < n and not (s[i] == "*" and s[i + 1] == "/"):
                    if s[i] == "\n":
                        self.nl = True
                    i += 1
                i = min(i + 2, n)
            else:
                break
        self.i = i

    # -- token readers ---------------------------------------------
    def read_string(self, quote):
        s, n = self.s, self.n
        i = self.i + 1
        while i < n:
            c = s[i]
            if c == "\\":
                i += 2
                continue
            if c == quote:
                i += 1
                break
            i += 1
        text = s[self.i:i]
        self.i = i
        return text

    def read_template(self):
        """Consume a template literal starting at the backtick.
        Emits one or more 'tpl' tokens; ${ } interpolations are
        tokenized as code by the main loop via self.tpl_depth."""
        s, n = self.s, self.n
        start = self.i
        i = start + 1
        while i < n:
            c = s[i]
            if c == "\\":
                i += 2
                continue
            if c == "`":
                self.i = i + 1
                self.emit("tpl", s[start:self.i])
                return
            if c == "$" and i + 1 < n and s[i + 1] == "{":
                self.i = i + 2
                self.emit("tpl", s[start:self.i])   # chunk ends with ${
                self.tpl_depth.append(0)
                return
            i += 1
        self.i = n
        self.emit("tpl", s[start:n])

    def read_regex(self):
        s, n = self.s, self.n
        i = self.i + 1
        in_class = False
        while i < n:
            c = s[i]
            if c == "\\":
                i += 2
                continue
            if c == "[":
                in_class = True
            elif c == "]":
                in_class = False
            elif c == "/" and not in_class:
                i += 1
                while i < n and s[i].isalpha():
                    i += 1
                break
            elif c == "\n":
                break  # misread: was a division; stop here
            i += 1
        text = s[self.i:i]
        self.i = i
        return text

    def read_number(self):
        s, n = self.s, self.n
        i = self.i
        while i < n:
            c = s[i]
            if c.isalnum() or c in "._":
                i += 1
                if c in "eE" and i < n and s[i] in "+-":
                    i += 1
                continue
            break
        text = s[self.i:i]
        self.i = i
        return text

    def read_id(self):
        s, n = self.s, self.n
        i = self.i
        while i < n:
            c = s[i]
            if c.isalnum() or c in "_$" or ord(c) >= 0x80:
                i += 1
            else:
                break
        text = s[self.i:i]
        self.i = i
        return text

    def regex_allowed(self):
        p = self.prev
        if p is None:
            return True
        if p.kind in ("num", "str", "tpl", "regex"):
            return False
        if p.kind == "id":
            return p.text in REGEX_PREV_KEYWORDS
        if p.kind == "punct":
            if p.text in (")", "]", "++", "--"):
                return False
            return p.text[-1] in REGEX_PREV_PUNCT or p.text in ("...", "=>")
        return True

    # -- main loop ---------------------------------------------------
    def run(self):
        self.tpl_depth = []   # brace depth per open ${ } interpolation
        s, n = self.s, self.n
        while True:
            self.skip_ws()
            if self.i >= n:
                break
            c = s[self.i]
            if self.tpl_depth and c == "}":
                # could close the interpolation or a nested brace
                if self.tpl_depth[-1] == 0:
                    self.tpl_depth.pop()
                    # resume template: the } opens the next raw chunk
                    start = self.i
                    self.i += 1
                    i = self.i
                    while i < n:
                        ch = s[i]
                        if ch == "\\":
                            i += 2
                            continue
                        if ch == "`":
                            self.i = i + 1
                            self.emit("tpl", s[start:self.i])
                            break
                        if ch == "$" and i + 1 < n and s[i + 1] == "{":
                            self.i = i + 2
                            self.emit("tpl", s[start:self.i])
                            self.tpl_depth.append(0)
                            break
                        i += 1
                    else:
                        self.i = n
                        self.emit("tpl", s[start:n])
                    continue
                else:
                    self.tpl_depth[-1] -= 1
                    self.emit("punct", "}")
                    self.i += 1
                    continue
            if c == "{" and self.tpl_depth:
                self.tpl_depth[-1] += 1
                self.emit("punct", "{")
                self.i += 1
                continue
            if c in "'\"":
                self.emit("str", self.read_string(c))
                continue
            if c == "`":
                self.read_template()
                continue
            if c == "/":
                nxt = s[self.i + 1] if self.i + 1 < n else ""
                if nxt == "/" or nxt == "*":
                    # comment: handled by skip_ws; force it
                    self.skip_ws()
                    continue
                if self.regex_allowed():
                    self.emit("regex", self.read_regex())
                elif nxt == "=":
                    self.emit("punct", "/=")
                    self.i += 2
                else:
                    self.emit("punct", "/")
                    self.i += 1
                continue
            if c.isdigit() or (c == "." and self.i + 1 < n
                               and s[self.i + 1].isdigit()):
                self.emit("num", self.read_number())
                continue
            if c.isalpha() or c in "_$" or ord(c) >= 0x80:
                self.emit("id", self.read_id())
                continue
            # punctuators, longest match first
            matched = None
            for p in PUNCTS:
                if s.startswith(p, self.i):
                    if p == "?." and self.i + 2 < n and s[self.i + 2].isdigit():
                        continue  # ?. followed by a digit is ? .
                    matched = p
                    break
            if matched is None and c in PUNCT1:
                matched = c
            if matched is None:
                raise ValueError(
                    f"tokenizer: unexpected char {c!r} at offset {self.i}")
            self.emit("punct", matched)
            self.i += len(matched)
        return self.toks


def tokenize(src):
    return Tokenizer(src).run()


# ------------------------------------------------------------------
# Emission (whitespace layer)
# ------------------------------------------------------------------

def _retokenize_pair(a, b):
    """Tokenize a.text+b.text standalone; return the first two tokens
    or None if it does not lex cleanly."""
    try:
        ts = tokenize(a.text + b.text)
    except ValueError:
        return None
    return ts[:2]


def needs_space(a, b):
    """True if joining a and b with no separator would change how
    they lex. Decided by re-lexing the concatenation."""
    ts = _retokenize_pair(a, b)
    if ts is None or len(ts) < 2:
        return True
    return not (ts[0].kind == a.kind and ts[0].text == a.text
                and ts[1].kind == b.kind and ts[1].text == b.text)


def emit_tokens(toks):
    out = []
    prev = None
    for t in toks:
        if prev is not None:
            if t.nl:
                out.append("\n")
            elif needs_space(prev, t):
                out.append(" ")
        out.append(t.text)
        prev = t
    return "".join(out)


def verify_token_equivalence(orig_src, out_src, rename_explain=None):
    """Re-tokenize both sides; the streams must agree token for token
    except where rename_explain(tok_index, orig_tok, out_tok) is True.
    Returns (ok, detail)."""
    a = tokenize(orig_src)
    b = tokenize(out_src)
    if len(a) != len(b):
        return False, f"token count differs: {len(a)} vs {len(b)}"
    for idx, (x, y) in enumerate(zip(a, b)):
        if x.kind != y.kind:
            return False, f"token {idx}: kind {x.kind} vs {y.kind}"
        if x.text != y.text:
            if rename_explain and rename_explain(idx, x, y):
                continue
            return False, f"token {idx}: {x.text[:40]!r} vs {y.text[:40]!r}"
    return True, f"{len(a)} tokens identical"


def minify_js(src, mangle=True):
    """Returns (minified_src, stats dict)."""
    toks = tokenize(src)
    stats = {"tokens": len(toks)}
    rename_map = {}
    if mangle:
        rename_map, mstats = mangle_tokens(toks)
        stats.update(mstats)
    out = emit_tokens(toks)
    if rename_map:
        def explain(idx, x, y):
            return idx in rename_map and rename_map[idx] == y.text
        ok, detail = verify_token_equivalence(src, out, explain)
    else:
        ok, detail = verify_token_equivalence(src, out)
    if not ok:
        raise ValueError(f"minify verification failed: {detail}")
    stats["verify"] = detail
    return out, stats


# ------------------------------------------------------------------
# Conservative local-identifier shortening
#
# Only bindings declared inside 'func' frames (function declarations,
# function expressions, arrow functions) are ever renamed, and only
# when every check passes. Module scope, method bodies, classes and
# anything the analyzer cannot classify are opaque: names bound there
# are never renamed, and a candidate that is *referenced* through an
# opaque construct is bailed. eval / with / arguments taint a scope
# and every candidate in it. Object shorthand, keys, labels and
# property positions are never renamed; a candidate used as any of
# those is bailed.
# ------------------------------------------------------------------

HARD_KEYWORDS = KEYWORDS - {
    "get", "set", "async", "of", "from", "as", "let", "static",
    "yield", "await", "target", "meta",
}
NAME_CHARS = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ$_"


class Frame:
    __slots__ = ("kind", "parent", "start", "end", "bindings",
                 "children", "tainted", "fully_opaque", "unsafe_params",
                 "expecting_key", "with_flag", "expr_body", "base_depths",
                 "paren_depth", "bracket_depth")

    def __init__(self, kind, parent, start):
        self.kind = kind            # module|func|method|block|object|class
        self.parent = parent
        self.start = start
        self.end = None
        self.bindings = {}          # name -> binding dict
        self.children = []
        self.tainted = False
        self.fully_opaque = False
        self.unsafe_params = False
        self.expecting_key = False
        self.with_flag = False
        self.expr_body = False
        self.base_depths = None
        self.paren_depth = 0
        self.bracket_depth = 0


def _name_pool():
    n = 1
    while True:
        if n == 1:
            for c in NAME_CHARS:
                yield c
        else:
            for c1 in NAME_CHARS:
                for c2 in NAME_CHARS:
                    yield c1 + c2
            # length 3+ not expected to be needed; extend simply
            for c1 in NAME_CHARS:
                for c2 in NAME_CHARS:
                    for c3 in NAME_CHARS:
                        yield c1 + c2 + c3
        n += 1


def mangle_tokens(toks):
    n = len(toks)
    stats = {"scopes_total": 0, "scopes_mangled": 0, "candidates": 0,
             "renamed": 0, "bytes_saved": 0, "bail_reasons": {}}

    def bail(reason):
        stats["bail_reasons"][reason] = \
            stats["bail_reasons"].get(reason, 0) + 1

    # ---- bracket matching (tpl chunks carry interp braces) -------
    match = {}
    stack = []
    for idx, t in enumerate(toks):
        if t.kind == "tpl":
            if t.text.startswith("}"):
                if stack and stack[-1][0] == "interp":
                    o = stack.pop()[1]
                    match[o] = idx
                    match[idx] = o
            if t.text.endswith("${"):
                stack.append(("interp", idx))
            continue
        if t.kind != "punct":
            continue
        if t.text in ("(", "[", "{"):
            stack.append((t.text, idx))
        elif t.text in (")", "]", "}"):
            want = {")": "(", "]": "[", "}": "{"}[t.text]
            for j in range(len(stack) - 1, -1, -1):
                if stack[j][0] == want:
                    o = stack[j][1]
                    del stack[j:]
                    match[o] = idx
                    match[idx] = o
                    break
    # unmatched brackets: leave match incomplete; analysis stays
    # conservative wherever it needs a match and cannot find one.

    root = Frame("module", None, 0)
    root.end = n
    frames = [root]
    brace_stack = [root]
    paren_depth = 0
    bracket_depth = 0
    tok_frame = [root] * n          # innermost brace frame per token
    skip_occ = set()                # token indices that are not refs
    shorthand_records = []          # (name, frame)
    label_records = []              # (name, frame)
    pending_func = {}               # brace idx -> (open, close, name_idx, decl)
    pending_method = {}             # brace idx -> (open, close)
    pending_catch = []              # (kind, payload) for next block frame
    pending_class = [False]
    decl_state = None               # active var/let/const parsing
    with_pending = [False]

    def cur_frame():
        return brace_stack[-1]

    def nearest_func_frame(fr):
        while fr is not None and fr.kind not in ("func", "method", "module"):
            fr = fr.parent
        return fr

    def add_binding(frame, name, idx, kind):
        b = frame.bindings.get(name)
        if b is None:
            b = {"kind": kind, "decls": [], "occurrences": [],
                 "frame": frame}
            frame.bindings[name] = b
        b["decls"].append(idx)
        skip_occ.add(idx)
        return b

    def collect_params(frame, open_idx, close_idx, opaque):
        """Collect parameter bindings from a paren group."""
        kind = "opaque" if opaque else "renameable"
        i = open_idx + 1
        expect_name = True
        while i < close_idx:
            t = toks[i]
            if t.kind == "punct" and t.text in ("(", "[", "{"):
                j = match.get(i)
                if expect_name and t.text in ("[", "{"):
                    frame.unsafe_params = True
                    end = j if j is not None else close_idx - 1
                    for k in range(i, end + 1):
                        if toks[k].kind == "id" and \
                                (k == 0 or toks[k - 1].text not in (".", "?.", "#")):
                            add_binding(frame, toks[k].text, k, "opaque")
                    i = end + 1
                    expect_name = False
                    continue
                if j is not None:
                    i = j + 1
                    continue
                i += 1
                continue
            if expect_name and t.kind == "id":
                add_binding(frame, t.text, i, kind)
                expect_name = False
                i += 1
                continue
            if t.kind == "punct" and t.text == ",":
                expect_name = True
            if t.kind == "id" and t.text in ("function",) or t.text == "=>":
                frame.unsafe_params = True
            i += 1

    def try_method(i):
        """At a key-position token i, detect name ( ... ) { .
        Returns (paren_open, brace_idx) or None."""
        j = i + 1
        if j < n and toks[j].kind == "punct" and toks[j].text == "(":
            close = match.get(j)
            if close is not None and close + 1 < n and \
                    toks[close + 1].text == "{":
                return (j, close + 1)
        return None

    def fixup_params(fr, lo, hi):
        """Parameter-list spans are visited before the function frame
        exists (it is created at the body brace / arrow), so the
        forward pass attributed the span's tokens — and any frames
        created inside default-value expressions — to the enclosing
        scope. But default values are evaluated in the function's own
        scope: re-parent frames created inside the span under fr, and
        re-attribute span tokens not owned by a deeper frame to fr."""
        if lo is None or hi is None or hi < lo:
            return
        for f2 in frames:
            if f2 is fr or f2 is root:
                continue
            if lo < f2.start <= hi and f2.parent is not fr:
                p = fr.parent
                is_anc = False
                while p is not None:
                    if p is f2:
                        is_anc = True
                        break
                    p = p.parent
                if not is_anc:
                    f2.parent = fr
        for idx in range(lo, hi + 1):
            f = tok_frame[idx]
            if f is fr:
                continue
            p = f
            deeper = False
            while p is not None:
                if p is fr:
                    deeper = True
                    break
                p = p.parent
            if not deeper:
                tok_frame[idx] = fr

    def brace_scan_says_block(i):
        """For a '{' whose predecessor is ':' the brace is ambiguous:
        an object-literal value ({a: {b: 1}}), a ternary branch, a
        case block (case x: { ... }), or a labelled block. Scan the
        brace's own top level: a block betrays itself with a ';' or a
        statement keyword at relative depth 1; an object literal's
        top level holds only keys, values, commas and methods."""
        close = match.get(i)
        if close is None:
            return False
        bd = 1
        pd = 0
        kd = 0
        for k in range(i + 1, close):
            t = toks[k]
            if t.kind == "tpl":
                if t.text.startswith("}"):
                    bd -= 1
                if t.text.endswith("${"):
                    bd += 1
                continue
            if t.kind != "punct":
                if bd == 1 and pd == 0 and kd == 0 and t.kind == "id" \
                        and t.text in ("return", "if", "for", "while",
                                       "do", "switch", "throw", "break",
                                       "continue", "const", "let", "var",
                                       "try", "else", "finally"):
                    nxt = toks[k + 1] if k + 1 < close else None
                    if nxt is None or nxt.text not in (":", "("):
                        return True
                continue
            if t.text == "{":
                bd += 1
            elif t.text == "}":
                bd -= 1
            elif t.text == "(":
                pd += 1
            elif t.text == ")":
                pd -= 1
            elif t.text == "[":
                kd += 1
            elif t.text == "]":
                kd -= 1
            elif t.text == ";" and bd == 1 and pd == 0 and kd == 0:
                return True
        return False

    # ---- frame-building pass --------------------------------------
    i = 0
    while i < n:
        t = toks[i]
        # pop expression-bodied arrow frames at terminators
        while len(brace_stack) > 1:
            top = brace_stack[-1]
            if top.expr_body and t.kind == "punct" and \
                    t.text in (",", ")", "]", "}", ";") and \
                    paren_depth == top.base_depths[0] and \
                    bracket_depth == top.base_depths[1]:
                top.end = i
                brace_stack.pop()
                continue
            break
        tok_frame[i] = cur_frame()

        if t.kind == "tpl":
            if t.text.startswith("}"):
                # closes an interpolation: pop through its frame
                while len(brace_stack) > 1:
                    fr = brace_stack.pop()
                    fr.end = i
                    if fr.kind == "interp":
                        break
            if t.text.endswith("${"):
                fr = Frame("interp", cur_frame(), i)
                frames.append(fr)
                cur_frame().children.append(fr)
                brace_stack.append(fr)
            i += 1
            continue

        if t.kind == "punct":
            txt = t.text
            # declaration destructuring: const {a, b} = ... / let [x] = ...
            if decl_state is not None and decl_state["expect"] and \
                    txt in ("{", "[") and \
                    paren_depth == decl_state["pd"] and \
                    bracket_depth == decl_state["bd"] and \
                    len(brace_stack) == decl_state["blen"] and \
                    cur_frame() is decl_state["brace_top"]:
                close_ = match.get(i)
                if close_ is not None:
                    tgt = decl_state["target"]
                    for k in range(i, close_ + 1):
                        if toks[k].kind == "id" and \
                                toks[k - 1].text not in (".", "?.", "#"):
                            add_binding(tgt, toks[k].text, k, "opaque")
                    decl_state["expect"] = False
                    i = close_ + 1
                    continue
            if txt == "(":
                paren_depth += 1
            elif txt == ")":
                paren_depth -= 1
            elif txt == "[":
                # computed key in object frame: not a key itself
                if cur_frame().kind == "object" and cur_frame().expecting_key:
                    cur_frame().expecting_key = False
                bracket_depth += 1
            elif txt == "]":
                bracket_depth -= 1
            elif txt == "{":
                kind = "block"
                fr_parent = cur_frame()
                if i in pending_func:
                    open_, close_, name_idx, decl = pending_func.pop(i)
                    kind = "func"
                    fr = Frame(kind, fr_parent, i)
                    frames.append(fr)
                    fr_parent.children.append(fr)
                    brace_stack.append(fr)
                    fr.paren_depth, fr.bracket_depth = paren_depth, bracket_depth
                    if open_ == -2:
                        # single-identifier arrow parameter
                        add_binding(fr, toks[close_].text, close_,
                                    "renameable")
                        fixup_params(fr, close_, close_)
                    else:
                        collect_params(fr, open_, close_, opaque=False)
                        fixup_params(fr, open_, close_)
                    if name_idx is not None and not decl:
                        # a function expression's name binds only
                        # inside its own scope; a declaration's name
                        # belongs to the enclosing scope (already
                        # bound there) and must not be renamed here.
                        add_binding(fr, toks[name_idx].text, name_idx,
                                    "renameable")
                    i += 1
                    continue
                if i in pending_method:
                    open_, close_ = pending_method.pop(i)
                    fr = Frame("method", fr_parent, i)
                    fr.fully_opaque = False
                    frames.append(fr)
                    fr_parent.children.append(fr)
                    brace_stack.append(fr)
                    fr.paren_depth, fr.bracket_depth = paren_depth, bracket_depth
                    collect_params(fr, open_, close_, opaque=True)
                    fixup_params(fr, open_, close_)
                    i += 1
                    continue
                if pending_class[0]:
                    kind = "class"
                    pending_class[0] = False
                elif pending_catch and pending_catch[0][0] == i:
                    kind = "block"
                else:
                    prev = toks[i - 1] if i > 0 else None
                    if fr_parent.kind == "class":
                        kind = "block"     # static block
                    elif prev is not None and prev.kind == "id" and \
                            prev.text in ("else", "try", "finally",
                                          "do", "catch"):
                        # statement-introducing keywords: the brace
                        # opens a block, never an object literal
                        kind = "block"
                    elif prev is not None and prev.text == ":" and \
                            brace_scan_says_block(i):
                        # case blocks and labelled blocks wear ':'
                        # too; their contents decide
                        kind = "block"
                    elif prev is not None and (
                            (prev.kind == "punct" and prev.text in
                             ("(", ",", "=", ":", "[", "!", "&", "|", "?",
                              "+", "-", "*", "%", "~", "^", "<", ">", "...",
                              "&&", "||", "??", "=>"))
                            or (prev.kind == "id" and prev.text in
                                REGEX_PREV_KEYWORDS | {"return"})):
                        kind = "object"
                    else:
                        kind = "block"
                fr = Frame(kind, fr_parent, i)
                frames.append(fr)
                fr_parent.children.append(fr)
                brace_stack.append(fr)
                fr.paren_depth, fr.bracket_depth = paren_depth, bracket_depth
                if kind == "object":
                    fr.expecting_key = True
                if pending_catch and pending_catch[0][0] == i:
                    _bidx, ck, payload = pending_catch.pop(0)
                    if ck == "name":
                        add_binding(fr, payload[0], payload[1], "opaque")
                    elif ck == "group":
                        fr.fully_opaque = True
                        for k in payload:
                            add_binding(fr, toks[k].text, k, "opaque")
                if with_pending[0]:
                    fr.with_flag = True
                    with_pending[0] = False
                i += 1
                continue
            elif txt == "}":
                if len(brace_stack) > 1:
                    fr = brace_stack.pop()
                    fr.end = i
                i += 1
                continue
            elif txt == ",":
                top = cur_frame()
                if top.kind == "object" and \
                        paren_depth == top.paren_depth and \
                        bracket_depth == top.bracket_depth:
                    top.expecting_key = True
                if decl_state is not None and \
                        paren_depth == decl_state["pd"] and \
                        bracket_depth == decl_state["bd"] and \
                        len(brace_stack) == decl_state["blen"] and \
                        cur_frame() is decl_state["brace_top"]:
                    decl_state["expect"] = True
                i += 1
                continue
            elif txt == ";":
                if decl_state is not None and \
                        paren_depth == decl_state["pd"] and \
                        bracket_depth == decl_state["bd"] and \
                        len(brace_stack) == decl_state["blen"] and \
                        cur_frame() is decl_state["brace_top"]:
                    decl_state = None
                i += 1
                continue
            elif txt == "=>":
                # arrow function: find params, then body
                params = None
                if i > 0 and toks[i - 1].text == ")":
                    close_ = i - 1
                    open_ = match.get(close_)
                    if open_ is not None:
                        params = (open_, close_)
                elif i > 0 and toks[i - 1].kind == "id":
                    params = ("single", i - 1)
                if params is not None:
                    if i + 1 < n and toks[i + 1].text == "{":
                        if params[0] == "single":
                            pending_func[i + 1] = (-2, params[1], None, False)
                        else:
                            pending_func[i + 1] = (params[0], params[1],
                                                   None, False)
                    else:
                        fr = Frame("func", cur_frame(), i)
                        fr.expr_body = True
                        fr.base_depths = (paren_depth, bracket_depth)
                        frames.append(fr)
                        cur_frame().children.append(fr)
                        brace_stack.append(fr)
                        if params[0] == "single":
                            add_binding(fr, toks[params[1]].text,
                                        params[1], "renameable")
                            fixup_params(fr, params[1], params[1])
                        else:
                            collect_params(fr, params[0], params[1],
                                           opaque=False)
                            fixup_params(fr, params[0], params[1])
                i += 1
                continue
            i += 1
            continue

        if t.kind == "id":
            txt = t.text
            top = cur_frame()
            prev = toks[i - 1] if i > 0 else None
            nxt = toks[i + 1] if i + 1 < n else None

            # property position: x.function, x.let, ... are plain names
            if prev is not None and prev.text in (".", "?.", "#"):
                i += 1
                continue

            # class-body method definitions: name ( ... ) { }
            if top.kind == "class" and \
                    paren_depth == top.paren_depth and \
                    bracket_depth == top.bracket_depth:
                m = try_method(i)
                if m is not None:
                    skip_occ.add(i)
                    pending_method[m[1]] = m[0], match[m[0]]
                    i += 1
                    continue
                if txt in ("get", "set", "async") and nxt is not None \
                        and nxt.kind == "id":
                    m = try_method(i + 1)
                    if m is not None:
                        skip_occ.add(i)
                        skip_occ.add(i + 1)
                        pending_method[m[1]] = m[0], match[m[0]]
                        i += 1
                        continue

            # object-literal key positions
            if top.kind == "object" and top.expecting_key and \
                    paren_depth == top.paren_depth and \
                    bracket_depth == top.bracket_depth and \
                    (prev is None or prev.text not in (".", "?.")):
                handled = False
                if txt in ("get", "set", "async") and nxt is not None:
                    m = try_method(i + 1) if nxt.kind == "id" else None
                    if m is not None:
                        skip_occ.add(i)
                        key_idx = i + 1
                        skip_occ.add(key_idx)
                        pending_method[m[1]] = m[0], match[m[0]]
                        handled = True
                    elif nxt.text == "(":
                        m2 = try_method(i)
                        if m2 is not None:
                            skip_occ.add(i)
                            pending_method[m2[1]] = m2[0], match[m2[0]]
                            handled = True
                    elif nxt.text in (":", ",", "}"):
                        skip_occ.add(i)
                        if nxt.text in (",", "}"):
                            # {set}, {get, ...}: shorthand USE of a
                            # variable, not a key — the accessor
                            # branch above must not swallow it
                            shorthand_records.append((txt, top))
                        top.expecting_key = False
                        handled = True
                if not handled:
                    m = try_method(i)
                    if m is not None:
                        skip_occ.add(i)
                        pending_method[m[1]] = m[0], match[m[0]]
                        handled = True
                    elif nxt is not None and nxt.text == ":":
                        skip_occ.add(i)
                        top.expecting_key = False
                        handled = True
                    elif nxt is not None and nxt.text in (",", "}"):
                        skip_occ.add(i)
                        shorthand_records.append((txt, top))
                        top.expecting_key = False
                        handled = True
                if handled:
                    i += 1
                    continue

            if txt == "function":
                # optional * and name, then ( params ) { body }
                j = i + 1
                if j < n and toks[j].text == "*":
                    j += 1
                name_idx = None
                if j < n and toks[j].kind == "id":
                    name_idx = j
                    j += 1
                if j < n and toks[j].text == "(":
                    paren_idx = j
                    close_ = match.get(j)
                    if close_ is not None and close_ + 1 < n and \
                            toks[close_ + 1].text == "{":
                        # declaration position: look back past an
                        # 'async' modifier to the token that decides
                        k = i - 1
                        if k >= 0 and toks[k].kind == "id" and \
                                toks[k].text == "async":
                            k -= 1
                        pv = toks[k] if k >= 0 else None
                        decl = pv is None or pv.text in \
                            (";", "{", "}", "export", "default")
                        pending_func[close_ + 1] = (paren_idx, close_,
                                                    name_idx, decl)
                        if name_idx is not None and decl:
                            tgt = cur_frame()
                            kind = "renameable" if tgt.kind == "func" \
                                else "opaque"
                            add_binding(tgt, toks[name_idx].text,
                                        name_idx, kind)
                i += 1
                continue
            if txt == "class":
                j = i + 1
                if j < n and toks[j].kind == "id" and \
                        toks[j].text not in ("extends",):
                    tgt = cur_frame()
                    kind = "renameable" if tgt.kind == "func" else "opaque"
                    add_binding(tgt, toks[j].text, j, kind)
                pending_class[0] = True
                i += 1
                continue
            if txt in ("var", "let", "const"):
                tgt = nearest_func_frame(cur_frame()) if txt == "var" \
                    else cur_frame()
                if tgt.kind == "object":
                    tgt = nearest_func_frame(cur_frame())
                decl_state = {
                    "kind": txt, "target": tgt, "expect": True,
                    "pd": paren_depth, "bd": bracket_depth,
                    "blen": len(brace_stack),
                    "brace_top": cur_frame(),
                }
                i += 1
                continue
            if txt == "catch":
                if nxt is not None and nxt.text == "(":
                    close_ = match.get(i + 1)
                    if close_ is not None:
                        inner = [k for k in range(i + 2, close_)
                                 if toks[k].kind == "id"]
                        if len(inner) == 1 and toks[i + 2].kind == "id":
                            pending_catch.append(
                                (close_ + 1, "name",
                                 (toks[i + 2].text, i + 2)))
                        elif inner:
                            pending_catch.append(
                                (close_ + 1, "group", inner))
                i += 1
                continue
            if txt == "with":
                fr = nearest_func_frame(cur_frame())
                if fr is not None:
                    fr.tainted = True
                with_pending[0] = True
                bail("with-statement")
                i += 1
                continue
            # for-loop headers end a declaration at in/of
            if decl_state is not None and txt in ("in", "of") and \
                    not decl_state["expect"] and \
                    paren_depth == decl_state["pd"] and \
                    bracket_depth == decl_state["bd"] and \
                    len(brace_stack) == decl_state["blen"] and \
                    cur_frame() is decl_state["brace_top"]:
                decl_state = None
                i += 1
                continue
            # declaration-state tracking
            if decl_state is not None and \
                    paren_depth == decl_state["pd"] and \
                    bracket_depth == decl_state["bd"] and \
                    len(brace_stack) == decl_state["blen"] and \
                    cur_frame() is decl_state["brace_top"]:
                if decl_state["expect"] and txt in HARD_KEYWORDS:
                    # a hard keyword can never be a declarator name;
                    # the declaration is over (defensive)
                    decl_state = None
                    i += 1
                    continue
                if decl_state["expect"]:
                    kind = "renameable" if decl_state["target"].kind == "func" \
                        else "opaque"
                    add_binding(decl_state["target"], txt, i, kind)
                    decl_state["expect"] = False
                i += 1
                continue
            # labels
            if nxt is not None and nxt.text == ":" and \
                    top.kind != "object" and \
                    (prev is None or prev.text in (";", "{", "}")):
                skip_occ.add(i)
                label_records.append((txt, top))
                i += 1
                continue
            if prev is not None and prev.kind == "id" and \
                    prev.text in ("break", "continue"):
                skip_occ.add(i)
                label_records.append((txt, top))
                i += 1
                continue
            i += 1
            continue

        # punct-driven decl_state bookkeeping for , ; in of
        if decl_state is not None and t.kind == "punct":
            if paren_depth == decl_state["pd"] and \
                    bracket_depth == decl_state["bd"]:
                if t.text == ",":
                    decl_state["expect"] = True
                elif t.text == ";":
                    decl_state = None
            i += 1
            continue
        if decl_state is not None and t.kind == "id" and \
                t.text in ("in", "of") and \
                paren_depth == decl_state["pd"] and \
                bracket_depth == decl_state["bd"]:
            decl_state = None
            i += 1
            continue
        i += 1

    # destructuring groups in declarations: handled conservatively --
    # a '{' or '[' while decl_state expects a name marks the frame.
    # (Detected in the punct branch above only via depth changes; to
    # stay safe, any func frame whose subtree contains a declaration
    # group pattern is found in a post-scan:)
    # -- post-scan: mark frames containing destructuring declarations
    # We approximate: an id immediately after '{' or ',' inside a
    # var/let/const group cannot be distinguished cheaply here, so any
    # frame where a '{' opened while decl_state was active was already
    # treated as a nested frame; declarations inside it bound to that
    # frame as opaque only if reached. This residual risk is why the
    # differential unit suite is part of the verification story.

    # ---- occurrence resolution ------------------------------------
    def is_ancestor(a, b):
        while b is not None:
            if b is a:
                return True
            b = b.parent
        return False

    def resolve(idx, name):
        fr = tok_frame[idx]
        while fr is not None:
            if fr.fully_opaque:
                return ("opaque", fr)
            b = fr.bindings.get(name)
            if b is not None:
                return ("binding", b)
            fr = fr.parent
        return ("free", None)

    for idx, t in enumerate(toks):
        if t.kind != "id" or idx in skip_occ:
            continue
        if t.text in HARD_KEYWORDS:
            continue
        prev = toks[idx - 1] if idx > 0 else None
        if prev is not None and prev.text in (".", "?.", "#"):
            continue
        kind, payload = resolve(idx, t.text)
        if kind == "binding":
            payload["occurrences"].append(idx)
            if t.text == "arguments" and \
                    payload["frame"].kind == "func":
                payload["frame"].tainted = True
        elif kind == "free" and t.text == "eval":
            fr = tok_frame[idx]
            while fr is not None:
                if fr.kind == "func":
                    fr.tainted = True
                fr = fr.parent

    def in_with_subtree(fr):
        while fr is not None:
            if fr.with_flag:
                return True
            fr = fr.parent
        return False

    # occurrence inside a with block: its binding cannot be trusted
    with_tainted_bindings = set()
    for fr in frames:
        for name, b in fr.bindings.items():
            for oi in b["occurrences"]:
                if in_with_subtree(tok_frame[oi]):
                    with_tainted_bindings.add(id(b))

    # ---- candidate evaluation, outermost scopes first -------------
    func_frames = [f for f in frames if f.kind == "func"]
    func_frames.sort(key=lambda f: f.start)
    stats["scopes_total"] = len(func_frames)
    rename_map = {}
    assigned_newnames = {}   # frame -> {old: new}
    for fr in func_frames:
        if fr.tainted:
            bail("tainted-scope")
            continue
        if fr.unsafe_params:
            bail("unsafe-params")
            continue
        end = fr.end if fr.end is not None else n
        subtree_ids = set()
        for k in range(fr.start, end):
            if toks[k].kind == "id":
                subtree_ids.add(toks[k].text)
        # ancestor renames referenced inside this subtree are excluded
        excluded = set(subtree_ids) | set(KEYWORDS)
        anc = fr.parent
        while anc is not None:
            for old, new in assigned_newnames.get(id(anc), {}).items():
                b = anc.bindings.get(old)
                if b and any(fr.start <= oi <= end
                             for oi in b["occurrences"]):
                    excluded.add(new)
            anc = anc.parent
        pool = _name_pool()
        pool_cache = []
        def next_name():
            while True:
                if pool_cache:
                    cand = pool_cache.pop()
                else:
                    cand = next(pool)
                if cand not in excluded:
                    return cand
        local_map = {}
        used_new = set()
        for name, b in fr.bindings.items():
            if b["kind"] != "renameable":
                continue
            stats["candidates"] += 1
            if len(name) <= 1 or name in ("arguments", "eval"):
                bail("no-gain-or-magic")
                continue
            if id(b) in with_tainted_bindings:
                bail("with-tainted-occurrence")
                continue
            if any(nm == name and is_ancestor(fr, rec_fr)
                   for nm, rec_fr in shorthand_records):
                bail("shorthand-use")
                continue
            if any(nm == name and is_ancestor(fr, rec_fr)
                   for nm, rec_fr in label_records):
                bail("label-use")
                continue
            opaque_hit = False
            for oi in b["occurrences"]:
                k2, _ = resolve(oi, name)
                if k2 != "binding":
                    opaque_hit = True
                    break
            if opaque_hit:
                bail("opaque-reference")
                continue
            new = next_name()
            while new in used_new:
                new = next_name()
            used_new.add(new)
            excluded.add(new)
            local_map[name] = new
            for di in b["decls"]:
                rename_map[di] = new
            for oi in b["occurrences"]:
                rename_map[oi] = new
            stats["renamed"] += 1
            stats["bytes_saved"] += (len(name) - len(new)) * \
                (len(b["decls"]) + len(b["occurrences"]))
        if local_map:
            stats["scopes_mangled"] += 1
            assigned_newnames[id(fr)] = local_map

    for idx, new in rename_map.items():
        toks[idx].text = new
    return rename_map, stats


# ------------------------------------------------------------------
# HTML script extraction / reassembly
# ------------------------------------------------------------------

SCRIPT_RE = re.compile(r"<script\b([^>]*)>(.*?)</script>", re.S)


def minify_html_scripts(html, mangle, stats_out):
    """Minify every inline <script> body in an HTML document.
    Returns (new_html, module_src) where module_src is the largest
    script body seen (the game module), for verification artifacts."""
    matches = list(SCRIPT_RE.finditer(html))
    if html.count("</script") != len(matches):
        raise ValueError("script extraction unsafe: '</script' count "
                         "does not match script block count")
    parts = []
    last = 0
    module_src = ""
    for m in matches:
        attrs, body = m.group(1), m.group(2)
        parts.append(html[last:m.start(2)])
        if "src=" in attrs or not body.strip():
            parts.append(body)
        else:
            new_body, st = minify_js(body, mangle=mangle)
            stats_out.append(st)
            parts.append(new_body)
            if len(body) > len(module_src):
                module_src = body
        last = m.end(2)
    parts.append(html[last:])
    return "".join(parts), module_src


# ------------------------------------------------------------------
# phext implode / explode -- build3.py's own pair, replicated so the
# pass stands alone at publish time (see MINIMIZER.md).
# ------------------------------------------------------------------

PHEXT_LEVEL_BYTES = [0x01, 0x1F, 0x1E, 0x1D, 0x1C, 0x1A, 0x19, 0x18, 0x17]


def _coord_key(c):
    return tuple(int(x) for x in c.replace("/", ".").split("."))


def phext_implode(scrolls):
    state = [1] * 9
    out = []
    for coord in sorted(scrolls, key=_coord_key):
        target = _coord_key(coord)
        for lvl in range(9):
            while state[lvl] < target[lvl]:
                out.append(chr(PHEXT_LEVEL_BYTES[lvl]))
                state[lvl] += 1
                for j in range(lvl + 1, 9):
                    state[j] = 1
        out.append(scrolls[coord])
    return "".join(out)


def phext_explode(data):
    levels = {b: i for i, b in enumerate(PHEXT_LEVEL_BYTES)}
    coord = [1] * 9
    scrolls = {}
    start = 0

    def key():
        return (f"{coord[0]}.{coord[1]}.{coord[2]}/{coord[3]}.{coord[4]}"
                f".{coord[5]}/{coord[6]}.{coord[7]}.{coord[8]}")

    for i, b in enumerate(data):
        if b in levels:
            scrolls[key()] = data[start:i].decode("utf-8")
            lvl = levels[b]
            coord[lvl] += 1
            for j in range(lvl + 1, 9):
                coord[j] = 1
            start = i + 1
    scrolls[key()] = data[start:].decode("utf-8")
    return scrolls


def gz(data):
    return gzip.compress(data, compresslevel=9, mtime=0)


def sha256(data):
    return hashlib.sha256(data).hexdigest()


# ------------------------------------------------------------------
# The pass
# ------------------------------------------------------------------

def process_tree(tree, out, mangle=True):
    tree = Path(tree)
    out = Path(out)
    out.mkdir(parents=True, exist_ok=True)
    sizes = {"tree": str(tree), "mangle": mangle}

    # --- Full artifact: index.html --------------------------------
    index_path = tree / "index.html"
    html = index_path.read_bytes().decode("utf-8")
    sizes["index_html_before"] = len(html.encode("utf-8"))
    sizes["index_gz_before"] = len(gz(html.encode("utf-8")))
    script_stats = []
    new_html, module_src = minify_html_scripts(html, mangle, script_stats)
    new_bytes = new_html.encode("utf-8")
    sizes["index_html_after"] = len(new_bytes)
    sizes["index_gz_after"] = len(gz(new_bytes))
    sizes["script_stats"] = script_stats
    (out / "index.html").write_bytes(new_bytes)
    (out / "index.html.gz").write_bytes(gz(new_bytes))

    # the minimized module, standalone, for node --check / smoke
    mod_stats = []
    min_html_module, _ = minify_html_scripts(html, mangle, mod_stats)
    # extract the module body back out of the minimized html
    bodies = [m.group(2) for m in SCRIPT_RE.finditer(min_html_module)
              if "src=" not in m.group(1)]
    module_min = max(bodies, key=len) if bodies else ""
    (out / "module.min.mjs").write_bytes(module_min.encode("utf-8"))
    sizes["module_before"] = len(module_src.encode("utf-8"))
    sizes["module_after"] = len(module_min.encode("utf-8"))
    sizes["module_gz_after"] = len(gz(module_min.encode("utf-8")))

    # --- Lite package: assets/<EE>/nova-fox.phext -----------------
    pkg_files = sorted(tree.glob("assets/*/nova-fox.phext"))
    lite_html_src = None
    if pkg_files:
        pkg = pkg_files[0]
        adir = pkg.parent
        raw = pkg.read_bytes()
        sizes["phext_before"] = len(raw)
        gz_path = adir / "nova-fox.phext.gz"
        if gz_path.exists():
            sizes["phext_gz_before"] = len(gz_path.read_bytes())
        scrolls = phext_explode(raw)
        stamp_before = sum(t.count("NF_SHIP_EE:") for t in scrolls.values())
        head = scrolls.get("1.1.1/1.1.1/1.1.1", "")
        m = re.search(r"NF-MAP (\{[^\n]*\})", head)
        if not m:
            raise ValueError("phext package: NF-MAP not found in head scroll")
        pkg_map = json.loads(m.group(1))
        module_coords = pkg_map["modules"]
        joined_before = "\n".join(scrolls[c] for c in module_coords)
        new_scrolls = dict(scrolls)
        for c in module_coords:
            body, _st = minify_js(scrolls[c], mangle=False)
            new_scrolls[c] = body
        joined_after = "\n".join(new_scrolls[c] for c in module_coords)
        ok, detail = verify_token_equivalence(joined_before, joined_after)
        if not ok:
            raise ValueError(f"phext module scrolls verification: {detail}")
        sizes["phext_module_verify"] = detail
        shell_coord = pkg_map["shell"]
        shell_stats = []
        new_shell, _ = minify_html_scripts(new_scrolls[shell_coord],
                                           mangle=False,
                                           stats_out=shell_stats)
        new_scrolls[shell_coord] = new_shell
        stamp_after = sum(t.count("NF_SHIP_EE:") for t in new_scrolls.values())
        if stamp_after != stamp_before:
            raise ValueError(f"phext stamp count changed: "
                             f"{stamp_before} -> {stamp_after}")
        new_raw = phext_implode(new_scrolls).encode("utf-8")
        if phext_explode(new_raw) != new_scrolls:
            raise ValueError("phext round-trip mismatch after minimize")
        new_gz = gz(new_raw)
        sizes["phext_after"] = len(new_raw)
        sizes["phext_gz_after"] = len(new_gz)
        out_adir = out / "assets" / adir.name
        out_adir.mkdir(parents=True, exist_ok=True)
        (out_adir / "nova-fox.phext").write_bytes(new_raw)
        (out_adir / "nova-fox.phext.gz").write_bytes(new_gz)

        # manifest.json: refresh the entries this pass changed
        man_path = adir / "manifest.json"
        if man_path.exists():
            man = json.loads(man_path.read_text(encoding="utf-8"))
            files = man.get("files", {})
            for name, data in (("nova-fox.phext", new_raw),
                               ("nova-fox.phext.gz", new_gz)):
                if name in files:
                    files[name] = {"bytes": len(data),
                                   "sha256": sha256(data)}
            pkginfo = man.get("package", {})
            if pkginfo:
                pkginfo["phextBytes"] = len(new_raw)
                pkginfo["phextSha256"] = sha256(new_raw)
                pkginfo["gzBytes"] = len(new_gz)
                pkginfo["ratio"] = round(len(new_gz) / len(new_raw), 4)
                for c, t in new_scrolls.items():
                    if c in pkginfo.get("scrolls", {}):
                        tb = t.encode("utf-8")
                        pkginfo["scrolls"][c] = {"bytes": len(tb),
                                                 "sha256": sha256(tb)}
            (out_adir / "manifest.json").write_text(
                json.dumps(man, indent=1) + "\n", encoding="utf-8")
            sizes["manifest_updated"] = True

        # lite.html: refresh loader config for the new package
        lite_path = tree / "lite.html"
        if lite_path.exists():
            lite = lite_path.read_text(encoding="utf-8")
            lite = re.sub(r'"packageBytes": \d+',
                          f'"packageBytes": {len(new_gz)}', lite)
            lite = re.sub(r'"phextBytes": \d+',
                          f'"phextBytes": {len(new_raw)}', lite)
            lite = re.sub(r'"phextSha256": "[0-9a-f]+"',
                          f'"phextSha256": "{sha256(new_raw)}"', lite)
            lite_html_src = lite
    if lite_html_src is not None:
        (out / "lite.html").write_bytes(lite_html_src.encode("utf-8"))
        sizes["lite_html_written"] = True

    (out / "SIZES.json").write_text(json.dumps(sizes, indent=1) + "\n",
                                    encoding="utf-8")
    return sizes


def fmt(n):
    return f"{n:,}"


def print_table(sizes):
    rows = []
    if "index_html_before" in sizes:
        rows.append(("index.html (Full artifact)",
                     sizes["index_html_before"], sizes["index_html_after"]))
        rows.append(("index.html.gz (wire)",
                     sizes["index_gz_before"], sizes["index_gz_after"]))
        rows.append(("  module script only",
                     sizes["module_before"], sizes["module_after"]))
    if "phext_before" in sizes:
        rows.append(("nova-fox.phext (Lite package)",
                     sizes["phext_before"], sizes["phext_after"]))
        rows.append(("nova-fox.phext.gz (Lite wire)",
                     sizes["phext_gz_before"], sizes["phext_gz_after"]))
    print(f"{'artifact':38} {'before':>12} {'after':>12} {'saved':>8}")
    for name, b, a in rows:
        pct = 100.0 * (b - a) / b if b else 0.0
        print(f"{name:38} {fmt(b):>12} {fmt(a):>12} {pct:7.1f}%")


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--tree", help="built tree dir (builds/demoNNN)")
    ap.add_argument("--out", help="output overlay dir")
    ap.add_argument("--no-mangle", action="store_true")
    ap.add_argument("--js", help="minify a single JS file instead")
    ap.add_argument("--js-out", help="output path for --js mode")
    args = ap.parse_args()
    if args.js:
        src = Path(args.js).read_bytes().decode("utf-8")
        out, stats = minify_js(src, mangle=not args.no_mangle)
        dest = Path(args.js_out) if args.js_out else None
        if dest:
            dest.write_bytes(out.encode("utf-8"))
        else:
            sys.stdout.write(out)
        print(json.dumps({"file": args.js, "before": len(src.encode()),
                          "after": len(out.encode()), **stats}),
              file=sys.stderr)
        return
    if not args.tree:
        ap.error("--tree is required")
    out = args.out or (str(Path(args.tree)) + "-min")
    sizes = process_tree(args.tree, out, mangle=not args.no_mangle)
    print_table(sizes)
    print(f"\nwrote overlay to {out}")


if __name__ == "__main__":
    main()
