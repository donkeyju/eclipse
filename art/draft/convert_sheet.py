# 확대된 도트 이미지(여러 프레임 가로 나열)를 48x48 프레임 시트로 변환
import sys
from PIL import Image
from collections import deque
src, dst, nframes = sys.argv[1], sys.argv[2], int(sys.argv[3])
char_h = int(sys.argv[4]) if len(sys.argv) > 4 else 40
im = Image.open(src).convert('RGBA'); W, H = im.size; px = im.load()
# 1) 테두리와 이어진 흰 배경만 투명 처리 (캐릭터 안의 흰색은 보존)
def bgish(c): return c[3] < 30 or (c[0] > 225 and c[1] > 225 and c[2] > 225)
mask = [[False]*W for _ in range(H)]
q = deque()
for x in range(W):
    for y in (0, H-1): q.append((x, y))
for y in range(H):
    for x in (0, W-1): q.append((x, y))
while q:
    x, y = q.popleft()
    if 0 <= x < W and 0 <= y < H and not mask[y][x] and bgish(px[x, y]):
        mask[y][x] = True
        q.extend(((x+1, y), (x-1, y), (x, y+1), (x, y-1)))
for y in range(H):
    for x in range(W):
        if mask[y][x]: px[x, y] = (0, 0, 0, 0)
# 2) 세로로 빈 열을 기준으로 프레임 나누기
cols = [any(px[x, y][3] > 0 for y in range(H)) for x in range(W)]
segs = []; x = 0
while x < W:
    if cols[x]:
        s = x
        while x < W and cols[x]: x += 1
        segs.append((s, x))
    x += 1
segs = [s for s in segs if s[1]-s[0] > W/(nframes*6)]
print('segments', segs)
assert len(segs) == nframes, len(segs)
# 모든 프레임이 같은 색표를 쓰도록 전체 이미지로 팔레트를 한 번 만듦
pal_img = im.convert('RGB').quantize(colors=20, method=Image.Quantize.MEDIANCUT)
boxes = []
for s, e in segs:
    bb = im.crop((s, 0, e, H)).getbbox(); boxes.append((s+bb[0], bb[1], s+bb[2], bb[3]))
# 3) 모든 프레임에 같은 배율 적용 (가장 큰 키 = char_h 칸)
max_h = max(b[3]-b[1] for b in boxes); scale = char_h / max_h
print('src px per art px', 1/scale)
sheet = Image.new('RGBA', (48*nframes, 48), (0, 0, 0, 0))
for i, b in enumerate(boxes):
    c = im.crop(b)
    # 원본을 먼저 20색으로 줄이고, 각 칸에서 "가장 많이 나온 색"을 고름 (가운데 한 점보다 덜 뭉개짐)
    ca = c.split()[3]
    cq = c.convert('RGB').quantize(colors=20, method=Image.Quantize.MEDIANCUT, palette=pal_img).convert('RGBA'); cq.putalpha(ca)
    cp = cq.load()
    w = max(1, round(c.width*scale)); h = max(1, round(c.height*scale))
    f = Image.new('RGBA', (w, h)); fp = f.load()
    for yy in range(h):
        for xx in range(w):
            sx0, sx1 = int(xx/scale), max(int(xx/scale)+1, int((xx+1)/scale))
            sy0, sy1 = int(yy/scale), max(int(yy/scale)+1, int((yy+1)/scale))
            cnt = {}; opaque = 0; total = 0
            for sy in range(sy0+1, min(sy1-1, c.height)):
                for sx in range(sx0+1, min(sx1-1, c.width)):
                    v = cp[sx, sy]; total += 1
                    if v[3] > 128:
                        opaque += 1; cnt[v] = cnt.get(v, 0) + 1
            if total and opaque * 2 >= total and cnt:
                fp[xx, yy] = max(cnt, key=cnt.get)
            else:
                fp[xx, yy] = (0, 0, 0, 0)
    # 발 기준: 아래에서 4칸 위, 가로는 "발의 가운데"가 프레임 가운데(24)에 오게
    feet = [xx for yy in range(max(0, h-4), h) for xx in range(w) if fp[xx, yy][3] > 0]
    fx = sum(feet)/len(feet) if feet else w/2
    sheet.alpha_composite(f, (i*48 + round(24 - fx), 44-h))
# 4) 색 16개로 정리
alpha = sheet.split()[3]
q2 = sheet
q2.save(dst); print('saved', dst, q2.size)
