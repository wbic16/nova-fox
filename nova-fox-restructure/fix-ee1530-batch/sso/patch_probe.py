import pathlib
p = pathlib.Path.home()/"workspace/nova-fox-restructure/fix-ee1530-batch/sso/sso_probe.mjs"
s = p.read_text()
s = s.replace('''  await send("Page.enable"); await send("Runtime.enable");''',
'''  await send("Page.enable"); await send("Runtime.enable");
  const waitFox = async () => { for (let i = 0; i < 40; i++) {
    const ok = await evalJs("!!(window.NOVA_FOX3 && NOVA_FOX3.hasToken)");
    if (ok === true) return true; await sleep(1000); } return false; };''')
s = s.replace('''  await send("Page.navigate", { url: GAME }); await sleep(6000);''',
'''  await send("Page.navigate", { url: GAME }); await waitFox();''')
s = s.replace('''  await send("Page.navigate", { url: `${BASE}/api/game-login?back=${back}` });
  await sleep(6000);''',
'''  await send("Page.navigate", { url: `${BASE}/api/game-login?back=${back}` });
  await waitFox();''')
s = s.replace('''  const stored = await evalJs('localStorage.getItem("nova-phox-token")');
  step("fragment arrived and takeLoginToken stored the token",
    stored === TOKEN, stored ? stored.slice(0, 24) + "…" : String(stored));''',
'''  const stored = await evalJs('localStorage.getItem("nova-phox-token")');
  step("fragment arrived and takeLoginToken stored the token",
    stored === JSON.stringify(TOKEN), stored ? stored.slice(0, 24) + "…" : String(stored));''')
s = s.replace('''  await evalJs('document.querySelector("form").submit()'); await sleep(6000);
  const stored2 = await evalJs('localStorage.getItem("nova-phox-token")');
  step("after mock sign-in, the same #np_token= return completes and stores",
    stored2 === TOKEN, stored2 ? stored2.slice(0, 24) + "…" : String(stored2));''',
'''  await evalJs('document.querySelector("form").submit()'); await waitFox();
  const stored2 = await evalJs('localStorage.getItem("nova-phox-token")');
  step("after mock sign-in, the same #np_token= return completes and stores",
    stored2 === JSON.stringify(TOKEN), stored2 ? stored2.slice(0, 24) + "…" : String(stored2));''')
p.write_text(s)
print("patched")
