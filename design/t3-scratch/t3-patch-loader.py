p = "/home/wbic16/nf-env/areas/t3lite/builds/demo57/loader3.html"
s = open(p).read()
old = '''  setPhase("boot", 1, "the world is here");
  const page = shell.replace("/*__BUILT_MODULE__*/", parts.join("\\n"));
  document.open();
  document.write(page);
  document.close();'''
assert old in s, "loader boot block not found"
new = '''  setPhase("boot", 1, "the world is here");
  // The hand-off: the shell goes through document.write (the URL
  // stays lite.html, storage and assets keep their meaning), but
  // the module rides as a blob-URL module script. Written inline,
  // Chrome's document.write parser rejects the assembled module
  // with a SyntaxError the navigation parser never raises (the
  // monolith's whole life is the proof) — as a blob the module
  // never passes through the HTML parser at all.
  const moduleText = parts.join("\\n");
  const blobUrl = URL.createObjectURL(new Blob([moduleText], { type: "text/javascript" }));
  const page = shell
    .replace("/*__BUILT_MODULE__*/", "")
    .replace('<script type="module">', `<script type="module" src="${blobUrl}">`);
  if (!page.includes(`src="${blobUrl}"`)) throw new Error("the shell's module script took no source");
  document.open();
  document.write(page);
  document.close();'''
s = s.replace(old, new)
open(p, "w").write(s)
print("loader patched")
