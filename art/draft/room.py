import random, glob
from PIL import Image
random.seed(3)
W,H=640,360; N=9
cv=Image.new('RGBA',(W,H),(20,12,16,255))
ox,oy=W//2,70
def scr(i,j): return (ox+(i-j)*24, oy+(i+j)*12)
L=lambda p: Image.open(p).convert('RGBA')
floor=[L(f) for f in sorted(glob.glob('floor/*.png'))]
dirt=[floor[k] for k in (0,1,2,4,5)]; stone=[floor[k] for k in (6,7,8,9)]; ash=[floor[k] for k in (12,13)]; crack=[floor[k] for k in (10,11)]
for i in range(N):
  for j in range(N):
    x,y=scr(i,j)
    if 3<=i<=5: t=random.choice(stone)   # 돌길
    else: t=random.choice(dirt if random.random()<0.8 else ash+crack)
    cv.alpha_composite(t,(x-24,y))
items=[]
walls=[L(f) for f in sorted(glob.glob('walls/*.png'))]
props=[L(f) for f in sorted(glob.glob('props/*.png'))]
hero=L('/home/user/eclipse/art/sprites/daebyeol_SW/01_idle_SW_192x48.png').crop((0,0,48,48))
burn=L('burning/03.png')
def place(img,i,j,dx=0):  # bottom-center on tile center
  x,y=scr(i,j); items.append((i+j, img, (int(x-img.width//2+dx), int(y+12-img.height+6))))
for k in range(0,N,2): place(walls[3],k,-0.5) if False else None
# back walls: along j=0 row (top-right edge) and i=0 (top-left edge)
for k in range(0,N):
  if k!=4: place(walls[4],k,-0.6)
for k in range(0,N):
  place(walls[0],-0.6,k)
place(props[6],4,-0.4)          # gate in back
place(props[0],7,2)          # house
place(props[1],2,3); place(props[2],2,6)  # totems
place(props[3],6,7)          # hareubang
place(props[4],7,5); place(props[5],5,7); place(props[7],1,7); place(props[8],7,6)
place(burn,2,2)
place(hero,4,4)
for _,img,pos in sorted(items,key=lambda t:t[0]): cv.alpha_composite(img,pos)
cv.save('room.png'); cv.resize((W*2,H*2),Image.NEAREST).save('room_2x.png')
