import random, glob
from PIL import Image
random.seed(5)
W,H=640,360
cv=Image.new('RGBA',(W,H),(150,200,240,255))
# 하늘 그라데이션
for y in range(H):
    c=(int(120+y*0.25),int(180+y*0.15),245,255)
    for x in range(W): pass
import numpy as np
sky=np.zeros((H,W,4),np.uint8); 
for y in range(H): sky[y,:]=(int(110+y*0.3),int(170+y*0.18),240,255)
cv=Image.fromarray(sky)
L=lambda p: Image.open(p).convert('RGBA')
from PIL import ImageEnhance
def tone(im):
    a=im.split()[3]; rgb=ImageEnhance.Color(im.convert('RGB')).enhance(0.6); rgb=ImageEnhance.Brightness(rgb).enhance(0.7)
    o=rgb.convert('RGBA'); o.putalpha(a); return o
F=[tone(L(f)) for f in sorted(glob.glob('ch1/floor/*.png'))]
Wl=[L(f) for f in sorted(glob.glob('ch1/walls/*.png'))]
P=[L(f) for f in sorted(glob.glob('ch1/props/*.png'))]
Hz=[L(f) for f in sorted(glob.glob('ch1/hazard/*.png'))]
hero=L('/home/user/eclipse/art/sprites/daebyeol_SW/01_idle_SW_192x48.png').crop((0,0,48,48))
ox,oy=W//2,60
def scr(i,j): return (ox+(i-j)*24, oy+(i+j)*12)
# 섬 모양: ㄱ자 + 떨어진 작은 발판
cells=set()
for i in range(0,9):
  for j in range(0,4): cells.add((i,j))
for i in range(0,4):
  for j in range(4,9): cells.add((i,j))
island=[(6,7),(7,7),(6,8),(7,8)]
cells|=set(island)
items=[]
def put(img,i,j,dy=0,z=None):
  x,y=scr(i,j); items.append(((i+j) if z is None else z, img,(int(x-img.width//2),int(y+12-img.height+dy))))
# 멀리 구름
for k in range(7):
  c=Wl[random.choice([15,16])]; cv.alpha_composite(c,(random.randint(0,W-60),random.randint(150,330)))
flat=F[:12]; plain=[F[k] for k in (0,1,2,3,9,10,11)]
for (i,j) in sorted(cells,key=lambda t:t[0]+t[1]):
  edge = (i+1,j) not in cells or (i,j+1) not in cells
  if (i,j)==(2,6): continue
  t = random.choice(F[12:16]) if edge else (random.choice(flat) if random.random()<0.25 else random.choice(plain))
  x,y=scr(i,j); cv.alpha_composite(t,(x-24,y))
x,y=scr(2,6); cv.alpha_composite(Hz[2],(x-24,y-6))   # 무너지는 발판
# 뒤쪽 벽 (넝쿨 기둥) + 난간
for i in range(0,9,2): put(Wl[random.choice([0,2,3])],i,-0.7)
for j in range(1,9,2): put(Wl[4],-0.7,j)
put(Wl[8],5,3.6); put(Wl[7],2.6,6)
# 소품
put(P[0],6,1); put(P[1],1,1); put(P[3],3,2); put(P[4],7,3); put(P[6],1,5); put(P[7],7,8); put(P[8],0.2,7.5)
put(hero,4,2)
for _,img,pos in sorted(items,key=lambda t:t[0]): cv.alpha_composite(img,pos)
# 위에 매달린 넝쿨
for k,x in enumerate([40,130,470,560]): cv.alpha_composite(Wl[17+k%4],(x,0))
cv.save('ch1_room_toned.png'); cv.resize((W*2,H*2),Image.NEAREST).save('ch1_room_toned_2x.png')
