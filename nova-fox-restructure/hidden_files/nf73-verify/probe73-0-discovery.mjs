// Probe73-0: discovery — surfaces the later probes rely on.
import { boot, sleep, startPlay, MUSIC, rootPcFromAccent } from "./rig73.mjs";
const log = (...a) => console.log(...a);
const b = await boot({ port: 9620 });
try {
  const { booted, scheme } = await startPlay(b, log);
  log("music at spawn:", JSON.stringify(await b.evalJs(MUSIC)));
  await sleep(3500);
  log("music after 3.5s:", JSON.stringify(await b.evalJs(MUSIC)));
  log("bindings:", JSON.stringify(await b.evalJs("NOVA_FOX3.bindings()")));
  log("bindingFor strike:", JSON.stringify(await b.evalJs("NOVA_FOX3.bindingFor('strike')")));
  const pals = await b.evalJs("NOVA_FOX3.palettes()");
  for (const [id, p] of Object.entries(pals)) {
    log(`palette ${id}: accent=#${(p.accent >>> 0).toString(16).padStart(6, "0")} myRootPc=${rootPcFromAccent(p.accent)} fog=#${(p.fog >>> 0).toString(16).padStart(6, "0")}`);
  }
  const man = await b.evalJs("NOVA_FOX3.narration.manifest()");
  log("narration manifest keys:", JSON.stringify(Object.keys(man || {}).slice(0, 40)));
  log("narration state:", JSON.stringify(await b.evalJs("NOVA_FOX3.narration.state()")));
  const ready = {};
  for (const id of Object.keys(man || {}).slice(0, 12)) ready[id] = await b.evalJs(`NOVA_FOX3.narration.ready(${JSON.stringify(id)})`);
  log("narration ready(first12):", JSON.stringify(ready));
  // panel rows available
  await b.key("m", "KeyM"); await sleep(800);
  const rows = await b.evalJs(`(() => [...document.querySelectorAll('[data-portal]')].map(e => e.dataset.portal))()`);
  log("panel portal rows:", JSON.stringify(rows));
  await b.key("m", "KeyM"); await sleep(300);
  log("monsters nova:", JSON.stringify((await b.evalJs("NOVA_FOX3.monstersNear()")).slice(0, 8)));
  log("errors:", JSON.stringify(b.errors.slice(0, 3)));
} catch (e) { log("P0 ERROR", e.message); }
b.close(); process.exit(0);
