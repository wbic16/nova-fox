import pathlib, re
D = pathlib.Path.home()/"nf-ee1522/builds/demo101"
p = (D/"page3.html").read_text()
old = """  :root { color-scheme: dark; }"""
new = """  :root { color-scheme: dark; }
  /* F-GAME-68 (EE 1531): the Penny v1 font — Will's handwriting-program
     font, first cut under the Penny name. build3.py embeds the woff2
     (assets/Penny-v1.woff2) base64 in place of the token below, the
     same embed idiom as the narration audio and the WASM core, so the
     single file still opens from file:// with no network. */
  @font-face {
    font-family: "Penny v1";
    src: url("/*__PENNY_FONT_WOFF2__*/") format("woff2");
    font-weight: 100 900;
  }"""
assert old in p; p = p.replace(old, new, 1)
old2 = 'font-family: ui-sans-serif, system-ui, "Segoe UI", Helvetica, Arial, sans-serif;'
new2 = 'font-family: "Penny v1", ui-sans-serif, system-ui, "Segoe UI", Helvetica, Arial, sans-serif;'
assert old2 in p; p = p.replace(old2, new2)
# display text: every Georgia serif stack gets Penny v1 first, prior stack kept as fallback
n1 = p.count('font-family: Georgia, "Times New Roman", serif')
p = p.replace('font-family: Georgia, "Times New Roman", serif', 'font-family: "Penny v1", Georgia, "Times New Roman", serif')
n2 = p.count('font-family: Georgia, serif')
p = p.replace('font-family: Georgia, serif', 'font-family: "Penny v1", Georgia, serif')
print("georgia stacks rewired:", n1, n2)
(D/"page3.html").write_text(p)

b = (D/"build3.py").read_text()
old3 = """page = read("page3.html")
assert "/*__BUILT_MODULE__*/" in page
page = page.replace("/*__BUILT_MODULE__*/", module)"""
new3 = """# F-GAME-68: the Penny v1 font, embedded base64 as a data URI in the
# @font-face in page3.html — the build's own embed idiom (narration
# audio, WASM core). The font file ships in the tree at
# assets/Penny-v1.woff2 (sha256 pinned by the unit suite).
_font_path = HERE / "assets" / "Penny-v1.woff2"
assert _font_path.is_file(), "assets/Penny-v1.woff2 missing — the Penny v1 font ships with the tree"
PENNY_FONT_URI = "data:font/woff2;base64," + base64.b64encode(_font_path.read_bytes()).decode()
print(f"font: Penny v1 embedded ({_font_path.stat().st_size} bytes woff2)")


def embed_font(text):
    assert "/*__PENNY_FONT_WOFF2__*/" in text, "page carries no Penny font token"
    return text.replace("/*__PENNY_FONT_WOFF2__*/", PENNY_FONT_URI)


page = embed_font(read("page3.html"))
assert "/*__BUILT_MODULE__*/" in page
page = page.replace("/*__BUILT_MODULE__*/", module)"""
assert old3 in b; b = b.replace(old3, new3)
# lite shell also reads page3.html: apply the same embed there
old4 = '    shell_text = stamp(read("page3.html"))'
new4 = '    shell_text = stamp(embed_font(read("page3.html")))'
assert old4 in b; b = b.replace(old4, new4)
(D/"build3.py").write_text(b)

t = (D/"test3.mjs").read_text()
pins = r'''
// --- F-GAME-68: the game's text renders in the Penny v1 font ------------------
{
  console.log("\n== F-GAME-68: Penny v1 font ==");
  const page = readFileSync(new URL("./page3.html", import.meta.url), "utf8");
  const html = readFileSync(new URL("./index.html", import.meta.url), "utf8");
  const fontBytes = readFileSync(new URL("./assets/Penny-v1.woff2", import.meta.url));
  check("F-GAME-68: the shipped font file is Penny v1 (sha256 pinned)",
    createHash("sha256").update(fontBytes).digest("hex") ===
    "863fe150f32d3a69874c325597550d7fb326cb86c6617c964af45d0c3f1606bc",
    `${fontBytes.length} bytes`);
  check("F-GAME-68: page3.html declares the @font-face and puts Penny v1 first on body + display stacks (prior stacks kept as fallback)",
    page.includes('@font-face') && page.includes('font-family: "Penny v1";') &&
    page.includes('font-family: "Penny v1", ui-sans-serif, system-ui') &&
    page.includes('font-family: "Penny v1", Georgia, "Times New Roman", serif') &&
    page.includes('font-family: "Penny v1", Georgia, serif'));
  check("F-GAME-68: the built index.html carries the @font-face with the font embedded (data URI, no token left, no external fetch)",
    html.includes('@font-face') && html.includes('font-family: "Penny v1";') &&
    html.includes("data:font/woff2;base64,") &&
    !html.includes("/*__PENNY_FONT_WOFF2__*/") &&
    html.includes('font-family: "Penny v1", ui-sans-serif, system-ui'));
  check("F-GAME-68: the embedded data URI decodes to the shipped font file, byte for byte",
    (() => { const m = /data:font\/woff2;base64,([A-Za-z0-9+/=]+)/.exec(html);
      return !!m && Buffer.from(m[1], "base64").equals(fontBytes); })());
}

'''
anchor2 = 'console.log(`\\n${pass} passed, ${fail} failed`);'
assert anchor2 in t; t = t.replace(anchor2, pins + anchor2)
(D/"test3.mjs").write_text(t)
print("edit7 ok")
