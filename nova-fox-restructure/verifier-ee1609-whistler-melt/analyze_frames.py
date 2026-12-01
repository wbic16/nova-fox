import json, sys, os
from PIL import Image
import numpy as np

frames_dir = sys.argv[1]
meta = json.load(open(sys.argv[2]))  # verify2-output.json
frames = meta['whistler']['frames']
samples = meta['whistler']['samples']
t_dis = meta['whistler'].get('tDisWall')

def clusters(mask):
    # connected components (4-conn) on a boolean array, returns list of (area, cx, cy, w, h)
    h, w = mask.shape
    seen = np.zeros_like(mask)
    out = []
    from collections import deque
    for y in range(h):
        row = mask[y]
        for x in np.nonzero(row & ~seen[y])[0]:
            q = deque([(y, int(x))]); seen[y, x] = True
            pts = []
            while q:
                cy, cx = q.popleft(); pts.append((cx, cy))
                for dy, dx in ((1,0),(-1,0),(0,1),(0,-1)):
                    ny, nx = cy+dy, cx+dx
                    if 0 <= ny < h and 0 <= nx < w and mask[ny, nx] and not seen[ny, nx]:
                        seen[ny, nx] = True; q.append((ny, nx))
            xs = [p[0] for p in pts]; ys = [p[1] for p in pts]
            out.append((len(pts), sum(xs)/len(xs), sum(ys)/len(ys), max(xs)-min(xs)+1, max(ys)-min(ys)+1))
    return sorted(out, reverse=True)

rows = []
for f in frames:
    p = os.path.join(frames_dir, f['file'])
    im = np.asarray(Image.open(p).convert('RGB')).astype(int)
    # near-white: bright, low saturation (eyes flare 0xe8ffff blows out; teeth white)
    mx = im.max(axis=2); mn = im.min(axis=2)
    white = (mn > 185) & (mx - mn < 38)
    # restrict to central band where a faced monster's head/body sits
    band = np.zeros_like(white); band[40:330, 240:560] = True
    cl = clusters(white & band)
    top = cl[:5]
    rows.append({'idx': f['idx'], 'ts': f['ts'], 'wall': f['wall'], 'clusters': top,
                 'white_total': int((white & band).sum())})
    print(f['idx'], round(f['ts'],3), 'total', rows[-1]['white_total'],
          ' | '.join(f"a{a} @({cx:.0f},{cy:.0f}) {w}x{hh}" for a,cx,cy,w,hh in top))
json.dump(rows, open(os.path.join(frames_dir,'..','frames2-analysis.json'),'w'), indent=1)
print("tDisWall:", t_dis)
