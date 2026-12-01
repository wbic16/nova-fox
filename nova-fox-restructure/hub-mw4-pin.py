import pathlib, sys
p = pathlib.Path("/home/wbic16/nf-mw4/builds/demo73/test3.mjs")
s = p.read_text()
anchor = """    m._cancelSwap();
  }
}

console.log(`\\n${pass} passed, ${fail} failed`);"""
assert s.count(anchor) == 1, f"anchor count {s.count(anchor)}"
pin = """    m._cancelSwap();
  }

  // Motif suppression under the MW-4 edges: the REAL motif
  // suppressed() body reads the REAL engine resolveState(), so
  // the requests the edges register are what silences the layer.
  {
    const env = mkEnv(); const m = mkMusic(env);
    const motifSec = game.slice(game.indexOf("const motif = {"), game.indexOf("// ================= MUSIC STATES (MW-4"));
    const sm = motifSec.match(/\\n  suppressed\\(\\) \\{([\\s\\S]*?)\\n  \\},\\n/);
    const layer = { transitHold: false };
    if (sm) layer.suppressed = new Function("music", "return function suppressed() {" + sm[1] + "\\n};")(m);
    const baseFree = !!sm && layer.suppressed() === false;
    m.requestFade("transit", 1.2);
    const inTransit = layer.suppressed() === true;
    m.request("fight");
    const inFight = layer.suppressed() === true;
    m.release("fight");
    const backToTransit = layer.suppressed() === true;
    m.releaseFade("transit", 1.2);
    const backToBase = layer.suppressed() === false;
    layer.transitHold = true;
    const held = layer.suppressed() === true;
    check("MW-4: motif suppression preserved under the new edges — the layer is silent during TRANSIT and during FIGHT (fight-during-transit included), free only on BASE, and the transit hold suppresses it on its own",
      baseFree && inTransit && inFight && backToTransit && backToBase && held);
    m._cancelSwap();
  }
}

console.log(`\\n${pass} passed, ${fail} failed`);"""
p.write_text(s.replace(anchor, pin))
print("patched")
