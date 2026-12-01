// Try one WS hello with the token on argv; print the verdict.
const tok = process.argv[2];
const ws = new WebSocket("ws://127.0.0.1:18962/api/v2/mp");
const timer = setTimeout(() => { console.log("TIMEOUT (no welcome)"); process.exit(1); }, 6000);
ws.onopen = () => ws.send(JSON.stringify({ t: "hello", token: tok, realm: "nova" }));
ws.onmessage = (e) => {
  const m = JSON.parse(e.data);
  if (m.t === "welcome") { clearTimeout(timer); console.log("WELCOME id=" + m.id); process.exit(0); }
};
ws.onclose = (e) => { clearTimeout(timer); console.log("CLOSED code=" + e.code); process.exit(1); };
ws.onerror = () => { clearTimeout(timer); console.log("ERROR"); process.exit(1); };
