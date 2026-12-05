import sys, os
from PIL import Image
import numpy as np
from scipy import ndimage
src, out, scale, minarea = sys.argv[1], sys.argv[2], float(sys.argv[3]), int(sys.argv[4])
os.makedirs(out, exist_ok=True)
im = np.array(Image.open(src).convert('RGB')).astype(int)
r,g,b = im[...,0],im[...,1],im[...,2]
bg = (r>180)&(b>180)&(g<110)
fg = ~bg
lab, n = ndimage.label(ndimage.binary_dilation(fg, iterations=6))
objs = ndimage.find_objects(lab)
pieces=[]
for i,sl in enumerate(objs):
    h=sl[0].stop-sl[0].start; w=sl[1].stop-sl[1].start
    if h*w < minarea: continue
    pieces.append(sl)
pieces.sort(key=lambda s:(round(s[0].start/150), s[1].start))
rgba = np.dstack([im, np.where(fg,255,0)]).astype(np.uint8)
exact = sys.argv[5] if len(sys.argv)>5 else ''
for k,sl in enumerate(pieces):
    sub = fg[sl]; ys,xs = np.nonzero(sub)
    crop = Image.fromarray(rgba[sl][ys.min():ys.max()+1, xs.min():xs.max()+1])
    w=max(1,round(crop.width/scale)); h=max(1,round(crop.height/scale))
    if exact: w,h = map(int, exact.split('x'))
    small = crop.resize((w,h), Image.BOX)
    a=np.array(small); a[...,3]=np.where(a[...,3]>128,255,0)
    Image.fromarray(a).save(f"{out}/{k:02d}.png")
    print(k, crop.size, '->', (w,h))
