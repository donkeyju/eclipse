"""Compose the same prologue village scene 3 ways: current / strict pixel / rough HD painterly."""
import sys, numpy as np
from PIL import Image, ImageFilter, ImageDraw, ImageFont
import cv2

REPO = sys.argv[1]
OUT = sys.argv[2]
P = REPO + "/art/maps/prologue/"
W, H = 468, 216          # 19.5:9 (mobile landscape) at 1x game pixels
OX, OY = 234, 34         # screen position of cell (0,0) top vertex
GW, GH = 9, 9

def L(path):
    return Image.open(path).convert("RGBA")

def top(cx, cy):
    return OX + (cx - cy) * 24, OY + (cx + cy) * 12

# ---------- scene layout ----------
rng = np.random.default_rng(7)
fire_cells = {(5, 3), (6, 3), (5, 4), (2, 6)}
floor = {}
for y in range(GH):
    for x in range(GW):
        if (x, y) in fire_cells:
            floor[(x, y)] = L(P + "hazard/04.png" if (x + y) % 2 else P + "hazard/03.png")
        else:
            i = int(rng.choice([0, 1, 2, 3, 4, 5, 6, 7, 0, 1, 2]))
            floor[(x, y)] = L(P + "floor/%02d.png" % i)

objs = []  # (depth, cx, cy, img, anchor) anchor: 'wall' bottom at center+12, 'prop' bottom at center+8
def add(cx, cy, img, kind="prop"):
    objs.append((cx + cy, cx, cy, img, kind))

for x in range(GW):
    if x not in (4,):
        add(x, 0, L(P + "walls/01.png"), "wall")
for y in range(1, GH):
    if y not in (5,):
        add(0, y, L(P + "walls/00.png"), "wall")
add(0, 0, L(P + "walls/05.png"), "wall")
add(2, 2, L(P + "props/00.png"))        # burning thatched house
add(6, 1, L(P + "props/06.png"))        # red gate
add(6, 6, L(P + "props/01.png"))        # jangseung
add(8, 6, L(P + "props/02.png"))        # burning jangseung
add(1, 7, L(P + "props/03.png"))        # dolhareubang
add(4, 1, L(P + "props/04.png"))        # straw pile
add(3, 7, L(P + "props/05.png"))        # pot
add(2, 4, L(P + "props/05.png"))
add(6, 7, L(P + "props/08.png"))        # logs
add(8, 2, L(P + "props/07.png"))        # burning fence
hero = L(REPO + "/art/sprites/daebyeol_SW/01_idle_SW_192x48.png").crop((0, 0, 48, 48))
add(4, 4, hero, "hero")

def obj_pos(cx, cy, img, kind):
    tx, ty = top(cx, cy)
    cxs, cys = tx, ty + 12
    if kind == "wall":
        return int(cxs - img.width / 2), int(cys + 12 - img.height)
    if kind == "hero":
        return int(cxs - 24), int(cys + 6 - 48)
    return int(cxs - img.width / 2), int(cys + 8 - img.height)

fire_lights = [top(cx, cy) for cx, cy in fire_cells] + [top(2, 2), top(8, 6), top(8, 2)]
fire_lights = [(x, y + 6) for x, y in fire_lights]

def compose(tf=lambda im, k: im, bg=(8, 6, 10, 255)):
    canvas = Image.new("RGBA", (W, H), bg)
    for (cx, cy), im in sorted(floor.items(), key=lambda kv: kv[0][0] + kv[0][1]):
        tx, ty = top(cx, cy)
        im2 = tf(im, "floor")
        canvas.alpha_composite(im2, (tx - 24, ty + 24 - im2.height))
    for d, cx, cy, im, kind in sorted(objs, key=lambda o: (o[0], o[2])):
        im2 = tf(im, kind)
        x, y = obj_pos(cx, cy, im, kind)
        canvas.alpha_composite(im2, (x - (im2.width - im.width) // 2, y - (im2.height - im.height)))
    return canvas

# ---------- palette (26 colours, one dark set for every chapter) ----------
PAL_HEX = """0d0a10 1a1420 2a1f2e 3d2c3e 4a3a5e 6e5a86
2e2a33 45404a 615a63 857c80
3a2421 5a342a 7a4a33 9c6a45
6b4a2a 86603a b0844a
6e1f1a a8321c d0561c e8892e f2c46a
8a2a2a 3f4a2e c99a7a e8c2a0 5e4a4a 8a7468 372b3d 9b7b74""".split()
PAL = np.array([[int(h[i:i + 2], 16) for i in (0, 2, 4)] for h in PAL_HEX], float)

def to_lab(rgb):
    c = rgb / 255.0
    c = np.where(c > 0.04045, ((c + 0.055) / 1.055) ** 2.4, c / 12.92)
    M = np.array([[0.4124, 0.3576, 0.1805], [0.2126, 0.7152, 0.0722], [0.0193, 0.1192, 0.9505]])
    xyz = c @ M.T / np.array([0.9505, 1.0, 1.089])
    f = np.where(xyz > 0.008856, np.cbrt(xyz), 7.787 * xyz + 16 / 116)
    return np.stack([116 * f[..., 1] - 16, 500 * (f[..., 0] - f[..., 1]), 200 * (f[..., 1] - f[..., 2])], -1)

PAL_LAB = to_lab(PAL)

def quantize(arr_rgb, ban=None):
    lab = to_lab(arr_rgb.astype(float))
    d = ((lab[..., None, :] - PAL_LAB) ** 2).sum(-1)
    if ban is not None:
        d = d + ban
    return PAL[d.argmin(-1)].astype(np.uint8)

def mode_clean(idx_img, alpha):
    """remove lone pixels: a pixel whose 4 neighbours all share another colour takes that colour"""
    a = idx_img.copy()
    up, dn = np.roll(a, 1, 0), np.roll(a, -1, 0)
    lf, rt = np.roll(a, 1, 1), np.roll(a, -1, 1)
    same = (up == dn) & (dn == lf) & (lf == rt) & (up != a)
    a[same & alpha] = up[same & alpha]
    return a

def pixelize(im, kind):
    a = np.array(im)
    alpha = a[..., 3] > 127
    rgb = a[..., :3].astype(float)
    # darker, colder base (one mood for all chapters); keep warm fire pixels bright
    warm = (rgb[..., 0] > 170) & (rgb[..., 0] > rgb[..., 2] + 80)
    shade = 0.9 if kind != "hero" else 1.0
    warm_shade = 0.82 if kind != "hero" else 1.0
    rgb = np.where(warm[..., None], rgb * warm_shade, rgb * shade + np.array([2, 0, 8]))
    if kind == "floor":   # simpler, chunkier floor so the hero reads clearly
        rgb = cv2.medianBlur(np.clip(rgb, 0, 255).astype(np.uint8), 3).astype(float) * 0.92
    ban = None
    if kind != "hero":   # the moon-purple is reserved for the hero so he pops
        ban = np.zeros(len(PAL)); ban[[PAL_HEX.index("4a3a5e"), PAL_HEX.index("6e5a86")]] = 1e9
    q = quantize(np.clip(rgb, 0, 255), ban)
    key = q[..., 0].astype(int) * 65536 + q[..., 1].astype(int) * 256 + q[..., 2]
    key = mode_clean(key, alpha)
    q = np.stack([key >> 16, (key >> 8) & 255, key & 255], -1).astype(np.uint8)
    out = np.zeros_like(a)
    out[..., :3] = q
    out[..., 3] = np.where(alpha, 255, 0)
    if kind in ("prop", "hero", "wall"):
        # 1px outline in the darkest palette colour, same rule for every sprite
        pad = np.pad(out, ((1, 1), (1, 1), (0, 0)))
        al = pad[..., 3] > 0
        ring = (np.roll(al, 1, 0) | np.roll(al, -1, 0) | np.roll(al, 1, 1) | np.roll(al, -1, 1)) & ~al
        pad[ring] = [13, 10, 16, 255]
        return Image.fromarray(pad)
    return Image.fromarray(out)

def light_map(scale=1, soft=True):
    yy, xx = np.mgrid[0:H * scale, 0:W * scale] / scale
    lm = np.full((H * scale, W * scale), 0.72)
    for fx, fy in fire_lights:
        d = np.hypot(xx - fx, (yy - fy) * 1.6)
        lm += 0.5 * np.exp(-(d / 55.0) ** 2)
    hx, hy = top(4, 4)
    lm += 0.12 * np.exp(-(np.hypot(xx - hx, (yy - hy - 6) * 1.6) / 22.0) ** 2)   # hero moon glow
    vig = np.hypot((xx - W / 2) / (W / 2), (yy - H / 2) / (H / 2))
    lm *= np.clip(1.15 - 0.45 * vig ** 2, 0, 1.2)
    return lm

# ---------- 1) current ----------
cur = compose()
cur.convert("RGB").save(OUT + "/raw_current.png")

# ---------- 2) strict pixel ----------
pix = compose(pixelize, bg=(13, 10, 16, 255))
arr = np.array(pix.convert("RGB")).astype(float)
purple_idx = [PAL_HEX.index("4a3a5e"), PAL_HEX.index("6e5a86")]
was_purple = np.isin(arr[..., 0] * 65536 + arr[..., 1] * 256 + arr[..., 2], [PAL[i] @ [65536, 256, 1] for i in purple_idx])
ban = np.zeros(arr.shape[:2] + (len(PAL),))
ban[..., purple_idx] = np.where(was_purple, 0, 1e9)[..., None]
# hero: drawn with his own light (not washed out by the fire) -> mask of visible hero pixels
def mask_tf(im, kind):
    a = np.array(im).copy()
    if kind == "floor":
        a[..., 3] = 0
    else:
        pi = np.array(pixelize(im, kind))
        if kind == "hero":
            a = pi; a[..., :3] = np.where(pi[..., 3:] > 0, 255, 0)
        else:
            a = pi; a[..., :3] = 0
    return Image.fromarray(a)
hero_mask = np.array(compose(mask_tf, bg=(0, 0, 0, 255)).convert("L")) > 128
lm = light_map()
# banded light: snap the light map to 4 steps so it reads as pixel-art shading, not a gradient
lm_b = np.minimum(np.round(lm * 3) / 3, 1.0)
lm_b = np.where(hero_mask, 1.0, lm_b)
tint = np.where(lm_b[..., None] > 1.0, np.array([1.06, 0.97, 0.88]), np.array([0.95, 0.93, 1.02]))
arr = np.clip(arr * lm_b[..., None] * tint, 0, 255)
arr = np.where(hero_mask[..., None], np.array(pix.convert("RGB")).astype(float), arr)
pix_arr = quantize(arr, ban)
Image.fromarray(pix_arr).save(OUT + "/raw_pixel.png")

# ---------- 3) rough HD painterly approximation ----------
S = 4
big = cur.convert("RGB").resize((W * S, H * S), Image.LANCZOS)
b = cv2.cvtColor(np.array(big), cv2.COLOR_RGB2BGR)
b = cv2.bilateralFilter(b, 9, 40, 9)
b = cv2.bilateralFilter(b, 9, 30, 9)
b = cv2.edgePreservingFilter(b, flags=1, sigma_s=20, sigma_r=0.2)
hd = cv2.cvtColor(b, cv2.COLOR_BGR2RGB).astype(float)
lmh = cv2.GaussianBlur(light_map(S).astype(np.float32), (0, 0), 6)
# cool ambient + warm firelight, like dark Hades-style lighting
amb = np.array([0.62, 0.62, 0.85])
warm = np.array([1.2, 0.95, 0.72])
mix = np.clip((lmh - 0.55) / 0.9, 0, 1)[..., None]
hd = hd * (amb * (1 - mix) + warm * mix) * (0.75 + 0.5 * lmh[..., None])
# additive ember glow
glow = np.zeros((H * S, W * S, 3), np.float32)
for fx, fy in fire_lights:
    cv2.circle(glow, (int(fx * S), int(fy * S)), 26 * S // 4, (255, 120, 40), -1)
glow = cv2.GaussianBlur(glow, (0, 0), 30)
hd = hd + glow * 0.2
# low fog at the bottom
yy = np.linspace(0, 1, H * S)[:, None, None]
hd = hd * (1 - 0.25 * yy ** 3) + np.array([40, 30, 55]) * 0.25 * yy ** 3
hd = np.clip(hd, 0, 255).astype(np.uint8)
Image.fromarray(hd).save(OUT + "/raw_hd.png")
print("ok")
