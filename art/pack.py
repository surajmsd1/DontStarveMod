"""Packs the PNG tiles from make_art.js into the game's texture format (KTEX, DXT5) plus atlas .xml files.
Usage: python3 pack.py <tile folder> <mod images folder>"""
import json, struct, sys, os
import numpy as np
from PIL import Image

def dxt5(img):
    a = np.asarray(img.convert('RGBA'), dtype=np.float32)
    h, w = a.shape[:2]
    b = a.reshape(h//4, 4, w//4, 4, 4).swapaxes(1, 2).reshape(-1, 16, 4)
    n = len(b)
    al = b[:, :, 3]
    a0, a1 = al.max(1), al.min(1)
    ra = np.where((a0 > a1)[:, None], np.rint((a0[:, None]-al)/np.maximum(a0-a1, 1)[:, None]*7), 0).astype(np.uint64)
    amap = np.array([0, 2, 3, 4, 5, 6, 7, 1], dtype=np.uint64)[ra.astype(int)]
    bits = np.zeros(n, np.uint64)
    for i in range(16): bits |= amap[:, i] << np.uint64(3*i)
    rgb, vis = b[:, :, :3], al > 8
    m = np.where(vis[:, :, None], rgb, np.nan)
    any_ = vis.any(1)
    m[~any_] = 0
    mean = np.nanmean(m, axis=1, keepdims=True)
    d = np.where(np.isnan(m), 0, m-mean)
    cov = np.einsum('nik,nil->nkl', d, d)
    v = np.ones((n, 3), np.float32)
    for _ in range(6):
        v = np.einsum('nkl,nl->nk', cov, v); v /= np.maximum(np.linalg.norm(v, axis=1, keepdims=True), 1e-6)
    t = np.einsum('nik,nk->ni', d, v)
    c0 = np.clip(mean[:, 0]+v*t.max(1)[:, None], 0, 255); c1 = np.clip(mean[:, 0]+v*t.min(1)[:, None], 0, 255)
    def to565(c):
        q = np.rint(c/255*np.array([31, 63, 31])).astype(np.uint32); return (q[:, 0] << 11) | (q[:, 1] << 5) | q[:, 2]
    def from565(q):
        return np.stack([(q >> 11)*255/31, ((q >> 5) & 63)*255/63, (q & 31)*255/31], 1)
    p, q = to565(c0), to565(c1)
    hi, lo = np.maximum(p, q), np.minimum(p, q)
    e0, e1 = from565(hi), from565(lo)
    pal = np.stack([e0, e1, (2*e0+e1)/3, (e0+2*e1)/3], 1)
    idx = ((rgb[:, :, None]-pal[:, None])**2).sum(3).argmin(2).astype(np.uint32)
    ci = np.zeros(n, np.uint32)
    for i in range(16): ci |= idx[:, i] << np.uint32(2*i)
    out = np.zeros(n, dtype=[('a0', 'u1'), ('a1', 'u1'), ('ab', 'V6'), ('c0', '<u2'), ('c1', '<u2'), ('ci', '<u4')])
    out['a0'], out['a1'], out['c0'], out['c1'], out['ci'] = a0, a1, hi, lo, ci
    out['ab'] = np.frombuffer(bits.astype('<u8').tobytes(), 'u1').reshape(-1, 8)[:, :6].copy().view('V6').ravel()
    return out.tobytes()

def save_tex(img, path):
    a = np.asarray(img.convert('RGBA'), dtype=np.float32).copy()
    a[:, :, :3] *= a[:, :, 3:]/255                      # the game expects premultiplied alpha
    img = Image.fromarray(np.rint(a).astype('u1'), 'RGBA').transpose(Image.FLIP_TOP_BOTTOM)  # and rows bottom-up
    mips = []
    w, h = img.size
    while w >= 1 and h >= 1:                            # the full chain down to 1x1, blocks are never below 4x4
        mips.append((w, h, dxt5(img.resize((max(w, 4), max(h, 4)), Image.LANCZOS) if mips else img))); w //= 2; h //= 2
    # header copied from a texture the game's own tools made: DXT5, 2D
    head = 0 | (2 << 4) | (1 << 9) | (len(mips) << 13) | (3 << 18) | (0xFFF << 20)
    with open(path, 'wb') as f:
        f.write(b'KTEX'+struct.pack('<I', head))
        for w, h, d in mips: f.write(struct.pack('<HHHI', w, h, 0, len(d)))
        for _, _, d in mips: f.write(d)

def atlas(name, size, placed, src, out):
    sheet = Image.new('RGBA', size)
    xml = ['<Atlas><Texture filename="%s.tex" /><Elements>' % name]
    for k, (x, y) in placed.items():
        t = Image.open(os.path.join(src, k+'.png')).convert('RGBA'); sheet.paste(t, (x, y))
        W, H = size; w, h = t.size; e = .5
        xml.append('<Element name="%s.tex" u1="%.6f" u2="%.6f" v1="%.6f" v2="%.6f" />' % (k, (x+e)/W, (x+w-e)/W, 1-(y+h-e)/H, 1-(y+e)/H))
    xml.append('</Elements></Atlas>')
    save_tex(sheet, os.path.join(out, name+'.tex'))
    open(os.path.join(out, name+'.xml'), 'w').write('\n'.join(xml)+'\n')

if __name__ == '__main__':
    src, out = sys.argv[1:3]
    L = json.load(open(os.path.join(src, 'layout.json')))
    sk = [k for k in L if k[:5] in ('boss_', 'veil_')]
    atlas('guide_sketches', (2048, 2048), {k: (i % 8*256, i//8*256) for i, k in enumerate(sk)}, src, out)
    ui = {'page': (0, 0), 'cover': (1024, 0), 'card': (0, 1024), 'bubble': (1024, 1024), 'tab': (1024, 1280), 'tab_on': (1536, 1280)}
    for i, k in enumerate(k for k in L if k.startswith('icon_')): ui[k] = (i*128, 1536)
    atlas('guide_ui', (2048, 2048), ui, src, out)
