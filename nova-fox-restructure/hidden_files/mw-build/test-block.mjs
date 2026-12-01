
// === MW-1/MW-2 (Music Wiring, EE 1323 design §1-§3) ===
{
  const mwGame = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  const mwPage = readFileSync(new URL("./page3.html", import.meta.url), "utf8");
  const mwBuild = readFileSync(new URL("./build3.py", import.meta.url), "utf8");
  const coreAt = mwGame.indexOf("// MUSIC-CORE-BEGIN");
  const coreEnd = mwGame.indexOf("// MUSIC-CORE-END");
  const coreSrc = (coreAt >= 0 && coreEnd > coreAt)
    ? mwGame.slice(coreAt, coreEnd) : "";
  const core = coreSrc ? new Function(coreSrc + `
    return { MUSIC_BUS_GAIN, MUSIC_DUCK_DB, MUSIC_XFADE_S,
      MUSIC_TRANSIT_XFADE_S, MUSIC_SUSTAIN_DB, MUSIC_FIGHT_FILE,
      MUSIC_TRANSIT_FILE, musicTrackForRealm, musicResolveState,
      musicDuckDbFor, musicBusGainFor, musicDbToGain, musicStem };`)() : null;
  check("MW-2: the music core block extracts and evaluates", !!core);
  if (core) {
    check("MW-1: every tracked realm names its re-tuned loop file",
      core.musicTrackForRealm("nova") === "01-nova-prime.ogg" &&
      core.musicTrackForRealm("ashfall") === "02-ashfall-haven.ogg" &&
      core.musicTrackForRealm("ni-knight") === "03-ni-knight.ogg" &&
      core.musicTrackForRealm("logos") === "04-logos-prime.ogg" &&
      core.musicTrackForRealm("elven") === "05-elven-path.ogg" &&
      core.musicTrackForRealm("orchid") === "06-orchid-flow.ogg" &&
      core.musicTrackForRealm("halycon") === "07-halycon-vector.ogg" &&
      core.musicTrackForRealm("delta") === "08-delta-wood.ogg" &&
      core.musicTrackForRealm("willow") === "09-best-willow.ogg" &&
      core.musicTrackForRealm("plain") === "10-plain-view.ogg");
    check("MW-2: Trust Fall has no track — silence under the wind (D-2)",
      core.musicTrackForRealm("trust") === null &&
      core.musicTrackForRealm("nowhere") === null);
    check("MW-1: the fight and traversal tracks are the set's 11 and 12",
      core.MUSIC_FIGHT_FILE === "11-monster-fight.ogg" &&
      core.MUSIC_TRANSIT_FILE === "12-rift-traversal.ogg");
    check("MW-2: state priority is a total order FIGHT > TRANSIT > BASE",
      core.musicResolveState(true, true) === "FIGHT" &&
      core.musicResolveState(true, false) === "FIGHT" &&
      core.musicResolveState(false, true) === "TRANSIT" &&
      core.musicResolveState(false, false) === "BASE");
    check("MW-2: the narration duck is -9 dB active, 0 dB idle (§1.3)",
      core.musicDuckDbFor(true) === -9 && core.musicDuckDbFor(false) === 0 &&
      core.MUSIC_DUCK_DB === -9);
    check("MW-2: duck and sustain gains match their dB figures",
      Math.abs(core.musicDbToGain(-9) - 0.3548) < 0.001 &&
      Math.abs(core.musicDbToGain(core.MUSIC_SUSTAIN_DB) - 0.5012) < 0.001 &&
      core.musicDbToGain(0) === 1);
    check("MW-2: the bus is 0.20 nominal and SETTINGS.music rides it (D-3)",
      core.MUSIC_BUS_GAIN === 0.20 && core.musicBusGainFor(1) === 0.20 &&
      core.musicBusGainFor(0.5) === 0.10 && core.musicBusGainFor(0) === 0 &&
      core.musicBusGainFor(undefined) === 0.20);
    check("MW-2: crossfades are the design's 2.5 s realm / 1.2 s transit",
      core.MUSIC_XFADE_S === 2.5 && core.MUSIC_TRANSIT_XFADE_S === 1.2);
    check("MW-2: a trackId is the file stem the fixtures will name",
      core.musicStem("01-nova-prime.ogg") === "01-nova-prime" &&
      core.musicStem(null) === null);
  }
  check("MW-2: SETTINGS.music defaults to 1.0 beside master/narration",
    mwGame.includes("{ master: 0.9, narration: 1.0, music: 1.0, renderScale: 1, viewDistance: 3 }"));
  check("MW-2: the chain is per-state gains -> bus -> duck -> sfx.master",
    mwGame.includes("this.bus.connect(this.duck); this.duck.connect(sfx.master);") &&
    mwGame.includes("const music = {"));
  check("MW-2: music shares sfx.ctx and never builds its own context",
    mwGame.includes("if (!sfx.ctx || !sfx.master) return false;") &&
    !mwGame.slice(mwGame.indexOf("const music = {"),
      mwGame.indexOf("function musicState()")).includes("new AC("));
  check("MW-2: the duck binds the narration surface as it stands (speakingId or queue)",
    mwGame.includes("!!narration.speakingId") &&
    mwGame.includes("narration.queue && narration.queue.length > 0"));
  check("MW-2: music.tick rides the frame beside battleStep",
    mwGame.includes("music.tick(); // MW-2: the music state machine rides the same frame"));
  check("MW-2: musicState() is the probe surface, exposed on NOVA_FOX3, motif null until MW-3",
    mwGame.includes("function musicState() { return music.state(); }") &&
    mwGame.includes("musicState: () => musicState(),") &&
    mwGame.includes("duckDb: this.duckDb, motif: null,"));
  check("MW-2: the audio panel gains the Music volume row and its wiring",
    mwPage.includes('id="aud-music"') &&
    mwGame.includes('$("aud-music").value = Math.round(SETTINGS.music * 100);') &&
    mwGame.includes("SETTINGS.music = Number(e.target.value) / 100;"));
  check("MW-1: build3.py wires audio/music into assets/<ee>/music with MUSIC_MANIFEST",
    mwBuild.includes('MUSIC_DIR = HERE.parent.parent / "audio" / "music"') &&
    mwBuild.includes('"const MUSIC_MANIFEST = "') &&
    mwBuild.includes('music_js + read("game3.js")'));
  // MW-1 asset manifest: the shipped OGG set, hash-verified in-tree.
  const eeM = mwGame.match(/NF_SHIP_EE:(\d+)/);
  const manUrl = eeM ? new URL(`./assets/${eeM[1]}/music/manifest.json`, import.meta.url) : null;
  let man = null;
  try { man = JSON.parse(readFileSync(manUrl, "utf8")); } catch (e) { /* named below */ }
  check("MW-1: the music manifest ships in assets/<ee>/music", !!man,
    manUrl ? String(manUrl) : "no EE token");
  if (man) {
    check("MW-1: the manifest carries exactly the 12 re-tuned loops",
      Array.isArray(man.tracks) && man.tracks.length === 12 &&
      man.base === `assets/${eeM[1]}/music/`);
    let manOk = true, total = 0;
    for (const tr of man.tracks) {
      try {
        const data = readFileSync(new URL(`./assets/${eeM[1]}/music/${tr.file}`, import.meta.url));
        const sha = createHash("sha256").update(data).digest("hex");
        if (data.length !== tr.bytes || sha !== tr.sha256) manOk = false;
        total += data.length;
      } catch (e) { manOk = false; }
    }
    check("MW-1: every shipped OGG matches its manifest bytes + sha256", manOk);
    check("MW-1: the set totals 7,807,978 bytes and the manifest agrees",
      total === 7807978 && man.totalBytes === total, `total=${total}`);
    const t1 = man.tracks.find((x) => x.id === "01-nova-prime");
    check("MW-1: track 01 is the re-tuned Nova loop (EE 1322 QC hash)",
      !!t1 && t1.scope === "realm:nova" &&
      t1.sha256 === "681b40756257c883c03ae54c5ee86fa5a430ff34dc6890b723d2e28035947c55");
    const t11 = man.tracks.find((x) => x.id === "11-monster-fight");
    const t12 = man.tracks.find((x) => x.id === "12-rift-traversal");
    check("MW-1: tracks 11/12 ride as fight/transit state scopes",
      !!t11 && t11.scope === "state:fight" && !!t12 && t12.scope === "state:transit");
  }
}
