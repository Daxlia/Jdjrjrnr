import random, math
from PIL import Image, ImageDraw
random.seed(7)
import os
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','art')
def hx(c): c=c.lstrip('#'); return tuple(int(c[i:i+2],16) for i in (0,2,4))
def mix(a,b,t): return tuple(int(a[i]*(1-t)+b[i]*t) for i in range(3))
INK=(46,28,52)
class S:
    def __init__(s,n=32): s.n=n; s.im=Image.new('RGBA',(n,n)); 
    def part(s,kind,xy,col,shade=True,line=True,noise=0.05):
        m=Image.new('1',(s.n,s.n)); d=ImageDraw.Draw(m)
        if kind=='e': d.ellipse(xy,fill=1)
        elif kind=='r': d.rectangle(xy,fill=1)
        elif kind=='rr': d.rounded_rectangle(xy,radius=3,fill=1)
        elif kind=='p': d.polygon(xy,fill=1)
        elif kind=='l': d.line(xy,fill=1,width=2)
        px=m.load(); o=s.im.load(); c=hx(col)
        pts=[(x,y) for y in range(s.n) for x in range(s.n) if px[x,y]]
        if not pts: return s
        get=lambda x,y: 0<=x<s.n and 0<=y<s.n and px[x,y]
        xs=[p[0] for p in pts]; ys=[p[1] for p in pts]; x0,x1,y0,y1=min(xs),max(xs),min(ys),max(ys)
        for x,y in pts:
            k=c
            if shade:
                t=((x-x0)/max(1,x1-x0)*0.4+(y-y0)/max(1,y1-y0)*0.6)
                if t<0.22: k=mix(c,(255,255,240),0.38)
                elif t<0.34 and (x+y)%2: k=mix(c,(255,255,240),0.38)
                elif t>0.78: k=mix(c,(60,20,80),0.28)
                elif t>0.66 and (x+y)%2: k=mix(c,(60,20,80),0.28)
                if random.random()<noise: k=mix(k,(60,20,80),0.12)
            o[x,y]=k+(255,)
        if line:
            for x,y in pts:
                for dx,dy in ((1,0),(-1,0),(0,1),(0,-1)):
                    a,b=x+dx,y+dy
                    if 0<=a<s.n and 0<=b<s.n and not px[a,b]: o[a,b]=INK+(255,)
        return s
    def dot(s,pts,col):
        for p in pts:
            if 0<=p[0]<s.n and 0<=p[1]<s.n: s.im.putpixel(p,hx(col)+(255,))
        return s
    def rect(s,xy,col): ImageDraw.Draw(s.im).rectangle(xy,fill=hx(col)+(255,)); return s
    def save(s,name,k=8): s.im.resize((s.n*k,s.n*k),Image.NEAREST).save(f'{OUT}/{name}.png'); return s
def spark(s,x,y,c='#ffffff'): return s.dot([(x,y),(x-1,y),(x+1,y),(x,y-1),(x,y+1)],c)
heart=[(4,11),(8,6),(13,6),(16,10),(19,6),(24,6),(28,11),(27,17),(16,28),(5,17)]
for name,col in (('heart','#f2455b'),('heart_empty','#6b5b7a')):
    s=S().part('p',heart,col)
    if name=='heart': s.dot([(8,10),(9,9),(10,9),(8,11),(11,9)],'#ffffff')
    s.save(name)
# ---- food
def F(n): return S()
f={}
s=S(); s.part('p',[(9,9),(23,9),(21,28),(11,28)],'#d9f4ff').part('p',[(11,15),(21,15),(20,26),(12,26)],'#3aa7f0',line=False).dot([(12,12),(12,13),(12,17),(13,18)],'#ffffff').save('f_water')
s=S(); s.part('r',[13,3,18,7],'#4a86e8').part('p',[(12,8),(19,8),(23,13),(23,29),(8,29),(8,13)],'#f4f1ff').part('r',[9,17,22,24],'#6fb1ff').dot([(14,20),(15,19),(16,20),(15,21),(15,22)],'#ffffff').save('f_milk')
s=S(); s.part('l',[(19,13),(23,3)],'#e84b6a').part('p',[(7,10),(24,10),(22,28),(9,28)],'#ffa51f').part('r',[6,9,25,11],'#fff2c8').part('e',[2,5,12,15],'#ffb52e').dot([(7,7),(7,8),(7,12),(4,10),(10,10),(7,10)],'#fff3b0').save('f_juice')
s=S(); s.part('l',[(18,10),(22,2)],'#7a4ddb').part('p',[(8,9),(24,9),(22,29),(10,29)],'#e9b98a').part('rr',[6,7,26,11],'#ffe9f2')
for x,y in ((11,25),(15,26),(19,25),(13,22),(17,22),(20,21)): s.part('e',[x-1,y-1,x+1,y+1],'#4a2530',line=False)
s.save('f_boba')
s=S(); s.part('e',[4,8,19,29],'#e5383b').part('e',[12,8,27,29],'#e5383b',line=False).part('e',[9,10,22,29],'#e5383b',line=False).part('l',[(16,10),(17,3)],'#7a4a24').part('p',[(18,6),(25,2),(24,8)],'#5cbf4a'); spark(s,9,13).save('f_apple')
s=S()
s.part('p',[(5,10),(27,10),(25,18),(20,26),(16,29),(12,26),(7,18)],'#f0364a').part('p',[(8,10),(11,4),(14,8),(16,3),(18,8),(22,4),(24,10),(16,13)],'#4fb548')
s.dot([(10,15),(15,17),(21,15),(12,21),(18,22),(15,25),(23,13)],'#ffe27a').save('f_berry')
s=S(); s.part('p',[(18,3),(24,9),(21,12),(27,8),(26,14),(20,15),(15,11)],'#4fb548').part('p',[(16,10),(23,16),(13,25),(4,30),(8,20)],'#ff8a1f').dot([(14,16),(15,17),(11,21),(12,22),(17,19),(9,25)],'#b8520a').save('f_carrot')
s=S(); s.part('p',[(5,13),(8,7),(16,5),(24,7),(27,13),(25,16),(25,28),(7,28),(7,16)],'#c9772e').part('p',[(8,14),(11,9),(21,9),(24,14),(22,16),(22,25),(10,25),(10,16)],'#ffe2a8',line=False).dot([(13,14),(18,19),(14,22),(20,13)],'#e8b766').save('f_bread')
s=S(); s.part('p',[(3,18),(24,6),(29,14),(29,25),(3,27)],'#ffc93c').part('p',[(3,18),(24,6),(29,14)],'#ffe17a')
for x,y,r in ((9,22,2),(19,19,3),(24,23,1),(21,11,1)): s.part('e',[x-r,y-r,x+r,y+r],'#d9901c',shade=False,line=False)
s.save('f_cheese')
s=S(); s.part('e',[4,4,28,28],'#d99a52',noise=0.18)
for x,y in ((11,11),(20,9),(23,18),(14,19),(17,25),(8,18),(17,14)): s.part('e',[x-1,y-1,x+1,y+1],'#5b2f22',line=False)
s.save('f_cookie')
s=S(); s.part('p',[(23,16),(30,7),(29,16),(30,25)],'#2f8fd8').part('e',[2,8,24,24],'#47b4ee').part('e',[5,17,18,23],'#cdefff',line=False).part('e',[6,11,10,15],'#ffffff',shade=False).dot([(8,13),(8,14),(9,13)],'#241530').dot([(15,11),(16,13),(16,15),(15,17),(19,13),(20,15),(19,17)],'#1d6aa8').save('f_fish')
s=S(); s.part('rr',[5,17,27,27],'#f6f1e8',noise=0.2).part('p',[(3,17),(8,9),(24,9),(29,17),(24,19),(8,19)],'#ff7f50').dot([(10,15),(11,14),(12,13),(16,15),(17,14),(18,13),(22,15),(23,14)],'#ffd0bd').part('r',[14,9,18,27],'#2f5d46').save('f_sushi')
s=S(); s.part('p',[(3,16),(20,8),(29,14),(29,27),(3,27)],'#ffd98a').part('p',[(3,16),(20,8),(29,14),(14,19)],'#ff9ec4').rect([4,22,28,23],'#ff6b9d').rect([4,19,14,20],'#ffffff').part('e',[14,5,20,11],'#e5383b'); s.dot([(16,7)],'#ffffff').save('f_cake')
s=S(); s.part('e',[3,6,29,29],'#d99a52').part('e',[4,5,28,23],'#ff7ab8')
s.part('e',[12,11,20,17],'#7a3f55',shade=False); 
for (x,y),c in zip(((9,11),(13,8),(20,8),(23,13),(8,17),(21,19),(14,20)),['#ffffff','#ffe14d','#6fe3ff','#ffffff','#ffe14d','#8bff8b','#6fe3ff']): s.dot([(x,y),(x+1,y)],c)
s.save('f_donut')
s=S(); s.part('p',[(2,11),(30,11),(26,22),(16,27),(6,22)],'#3faa4c').part('p',[(4,10),(28,10),(24,19),(16,23),(8,19)],'#ff4d63',line=False).rect([4,10,28,10],'#ffd9dd').dot([(10,14),(16,13),(22,14),(13,18),(19,18)],'#3b1420').save('f_melon')
s=S(); s.part('rr',[7,10,25,29],'#ffb000').part('r',[9,6,23,10],'#c98a4b').part('rr',[10,16,22,24],'#fff0c2').dot([(14,19),(15,19),(17,19),(18,19),(16,20),(14,21),(15,21),(17,21),(18,21)],'#b06a00').dot([(10,13),(10,14),(11,13)],'#fff6c8').save('f_honey')
s=S(); s.part('p',[(16,2),(20,11),(30,12),(22,18),(25,28),(16,22),(7,28),(10,18),(2,12),(12,11)],'#ffd23f'); s.dot([(13,15),(13,16),(19,15),(19,16),(14,19),(15,20),(16,20),(17,20),(18,19)],'#5b3300'); spark(s,12,9).save('f_star')
# ---- pet 48x48
def pet(name,body,belly,ear,acc=None,mood='happy',kind='ear'):
    s=S(48)
    s.part('e',[34,27,45,38],ear)
    if kind=='ear':
        s.part('p',[(9,22),(8,4),(21,13)],body).part('p',[(39,22),(40,4),(27,13)],body).part('p',[(11,16),(11,8),(17,13)],ear,line=False).part('p',[(37,16),(37,8),(31,13)],ear,line=False)
    else:
        s.part('e',[9,1,18,23],body).part('e',[30,1,39,23],body).part('e',[12,5,15,17],ear,line=False).part('e',[33,5,36,17],ear,line=False)
    s.part('e',[7,10,41,40],body,noise=0.04).part('e',[10,28,38,45],body,line=False).part('e',[15,29,33,43],belly,line=False)
    s.part('e',[11,40,20,46],body).part('e',[28,40,37,46],body)
    for x in (16,28):
        if mood=='blink': s.rect([x,25,x+4,26],'#2e1c34')
        elif mood=='joy': s.dot([(x,26),(x+1,25),(x+2,24),(x+3,25),(x+4,26),(x,25),(x+1,24),(x+2,23),(x+3,24),(x+4,25)],'#2e1c34')
        else:
            s.rect([x,21,x+4,27],'#2e1c34').rect([x+1,21,x+2,23],'#ffffff').dot([(x+3,26)],'#8fd8ff')
            if mood=='sad': s.dot([(x,20),(x+1,19),(x+2,19)] if x>20 else [(x+4,20),(x+3,19),(x+2,19)],'#2e1c34').rect([x+1,28,x+2,30],'#8fd8ff')
    s.rect([11,28,14,29],'#ff8fab').rect([34,28,37,29],'#ff8fab')
    if mood=='eat': s.rect([21,28,27,34],'#2e1c34').rect([22,32,26,33],'#ff5c7a')
    elif mood=='joy': s.rect([21,29,27,32],'#2e1c34').rect([22,31,26,31],'#ff5c7a')
    elif mood=='sad': s.dot([(22,31),(23,30),(24,30),(25,30),(26,31)],'#2e1c34')
    else: s.dot([(22,29),(23,30),(24,29),(25,30),(26,29)],'#2e1c34')
    if acc=='crown': s.part('p',[(16,12),(16,3),(20,7),(24,1),(28,7),(32,3),(32,12)],'#ffd23f'); s.dot([(24,8),(19,10),(29,10)],'#f2455b')
    if acc=='bow': s.part('p',[(24,37),(17,33),(17,42)],'#f2455b').part('p',[(24,37),(31,33),(31,42)],'#f2455b').part('e',[22,35,26,39],'#ff7a8c')
    if acc=='cap': s.part('e',[13,5,35,19],'#e84b3c').part('r',[13,13,35,17],'#c6362b').part('p',[(30,13),(44,17),(31,18)],'#c6362b')
    if acc=='glasses':
        d=ImageDraw.Draw(s.im)
        for x in (14,26): d.rectangle([x,20,x+8,28],outline=(46,28,52,255))
        d.line([22,23,26,23],fill=(46,28,52,255))
    if acc=='scarf': s.part('rr',[11,33,37,38],'#2fbf8f').part('r',[29,36,34,45],'#2fbf8f')
    if acc=='star': spark(s,7,8,'#ffe27a'); spark(s,42,11,'#ffe27a'); spark(s,4,33,'#ffffff'); spark(s,44,42,'#ffffff')
    s.save(name if mood=='happy' else name+'_'+mood,6)
for m in ('happy','blink','eat','joy','sad'):
    random.seed(11)
    pet('pet_mint','#7fe0bd','#e9fff5','#ff9db5','bow',mood=m)
    pet('pet_peach','#ffb27a','#fff1df','#ff7a8c',mood=m)
    pet('pet_snow','#f2efff','#ffffff','#ffb6cd','scarf',mood=m,kind='bunny')
    pet('pet_night','#6f63c9','#c9c2ff','#ffcf5c','glasses',mood=m)
    pet('pet_sun','#ffd54a','#fff6cc','#ff8a3d','cap',mood=m)
    pet('pet_berry','#ff86b0','#ffe3ee','#c2417a',None,mood=m,kind='bunny')
    pet('pet_king','#8fd0ff','#eaf7ff','#4a86e8','crown',mood=m)
    pet('pet_galaxy','#43318a','#8c74e8','#ff7ad9','star',mood=m)
# ---- game icons
def block(s,x,y,c,w=7): s.part('r',[x,y,x+w,y+w],c)
def tube(s,x,cols):
    s.part('rr',[x,3,x+8,29],'#dff3ff',shade=False)
    for i,c in enumerate(cols): s.part('r',[x+1,22-i*6,x+7,27-i*6],c,line=False)
s=S(); tube(s,3,['#3aa7f0','#ff5d73','#ffd23f']); tube(s,13,['#8bd646','#3aa7f0']); tube(s,22,['#ff5d73','#b06cff','#8bd646','#ffd23f']); s.save('g_water')
s=S()
for x,y,c in ((2,20,'#ff4d63'),(11,20,'#3aa7f0'),(20,20,'#ffd23f'),(2,11,'#ffd23f'),(11,11,'#ff4d63'),(20,2,'#3aa7f0')):
    s.part('e',[x,y,x+9,y+9],c); s.dot([(x+2,y+3),(x+3,y+2)],'#ffffff')
s.save('g_bubble')
s=S(); s.part('r',[13,2,18,29],'#c8cfe0')
for y,c in ((20,'#ff5d73'),(13,'#3aa7f0'),(6,'#8bd646')): s.part('p',[(7,y),(24,y),(27,y+3),(24,y+6),(7,y+6),(4,y+3)],c)
s.part('r',[5,28,26,30],'#8a93a8'); s.save('g_nuts')
s=S()
for x,y,c in ((3,3,'#c9813d'),(11,3,'#c9813d'),(11,11,'#c9813d'),(19,19,'#e0a45c'),(11,19,'#e0a45c'),(3,19,'#8f5128'),(19,11,'#8f5128')): block(s,x,y,c)
s.save('g_wood')
s=S(); s.part('r',[2,2,29,29],'#6d4324')
s.part('rr',[5,5,18,11],'#d99a52').part('rr',[21,5,27,19],'#d99a52').part('rr',[5,14,17,20],'#f2455b').part('rr',[5,23,11,27],'#d99a52').part('rr',[14,23,27,27],'#c9813d'); s.save('g_unblock')
def tile(s,x,y): s.part('rr',[x,y+2,x+13,y+17],'#c9a878').part('rr',[x,y,x+13,y+14],'#fff4dd')
s=S(); tile(s,9,2); s.part('e',[13,6,19,12],'#e5383b'); tile(s,2,13); s.part('p',[(9,15),(13,23),(5,23)],'#3faa4c'); tile(s,16,13); s.part('p',[(23,15),(27,20),(23,25),(19,20)],'#3aa7f0'); s.save('g_tile')
FONT={'1':'010110010010111','2':'110001010100111','3':'110001010001110','4':'101101111001001','8':'111101111101111'}
def num(s,ch,x,y,col,k=2):
    for i,b in enumerate(FONT[ch]):
        if b=='1': s.rect([x+(i%3)*k,y+(i//3)*k,x+(i%3)*k+k-1,y+(i//3)*k+k-1],col)
s=S(); s.part('rr',[2,2,29,29],'#fffaf0',shade=False); s.rect([11,3,11,28],'#8a7aa0').rect([20,3,20,28],'#8a7aa0').rect([3,11,28,11],'#8a7aa0').rect([3,20,28,20],'#8a7aa0'); num(s,'4',4,4,'#3a57c9',2); num(s,'1',13,13,'#e5383b'); num(s,'3',22,22,'#3a57c9'); num(s,'2',22,4,'#2e1c34'); s.save('g_sudoku')
s=S(); s.part('rr',[1,1,30,30],'#7a4ddb'); s.part('p',[(5,23),(4,8),(11,15),(16,5),(21,15),(28,8),(27,23)],'#ffd23f').part('r',[5,24,27,27],'#e8a51c'); s.dot([(10,20),(16,19),(22,20)],'#f2455b').save('g_crowns')
s=S(); s.part('e',[1,1,19,19],'#ffc62e'); s.part('e',[12,12,30,30],'#9db4ff'); s.part('e',[18,10,32,24],'#2e1c34',shade=False,line=False)
d=s.im.load()
for y in range(32):
    for x in range(32):
        if d[x,y][:3]==INK and (x-25)**2+(y-17)**2<50: d[x,y]=(0,0,0,0)
s.save('g_sunmoon')
s=S()
pic=['.11.11.','1111111','1111111','1111111','.11111.','..111..','...1...']
s.part('r',[1,1,30,30],'#fff4dd',shade=False)
for j,r in enumerate(pic):
    for i,c in enumerate(r): s.part('r',[3+i*4,3+j*4,5+i*4,5+j*4],'#f2455b' if c=='1' else '#e3d3b8',line=False)
s.save('g_nono')
s=S(); s.part('rr',[1,1,30,30],'#1f9e89')
ImageDraw.Draw(s.im).line([(7,7),(24,7),(24,15),(7,15),(7,24),(24,24)],fill=(255,240,180,255),width=4)
s.part('e',[3,3,11,11],'#ffffff').part('e',[20,20,28,28],'#ffd23f'); s.save('g_trail')
s=S(); s.part('rr',[1,1,30,30],'#3b4a7a'); s.part('r',[2,12,19,19],'#b8c4d8').part('r',[12,12,19,29],'#b8c4d8').part('r',[13,13,18,18],'#b8c4d8',line=False).rect([3,14,16,17],'#3ad0ff').rect([14,14,17,28],'#3ad0ff').part('e',[21,4,29,12],'#8bd646'); s.save('g_pipes')
s=S(); s.part('rr',[2,2,29,29],'#f2a33a'); 
for i,ch in enumerate('2'): pass
num(s,'2',5,9,'#ffffff',3); num(s,'4',18,9,'#ffffff',3); s.rect([14,16,17,17],'#ffffff'); s.save('g_2048')
s=S(); s.part('e',[6,7,26,27],'#4a4668'); 
for a in range(0,360,45):
    x=16+math.cos(math.radians(a))*13; y=17+math.sin(math.radians(a))*13
    ImageDraw.Draw(s.im).line([(16,17),(x,y)],fill=INK+(255,),width=2)
s.part('e',[8,9,24,25],'#4a4668'); s.rect([11,12,13,14],'#ffffff'); s.save('g_mines')
def hexa(s,cx,cy,c):
    s.part('p',[(cx-9,cy),(cx-5,cy-5),(cx+4,cy-5),(cx+8,cy),(cx+8,cy+2),(cx+4,cy+7),(cx-5,cy+7),(cx-9,cy+2)],mixc(c)) ; s.part('p',[(cx-9,cy),(cx-5,cy-5),(cx+4,cy-5),(cx+8,cy),(cx+4,cy+4),(cx-5,cy+4)],c)
def mixc(c): return '#%02x%02x%02x'%mix(hx(c),(60,20,80),0.35)
s=S(); hexa(s,11,21,'#3aa7f0'); hexa(s,22,23,'#8bd646'); hexa(s,11,15,'#ff5d73'); hexa(s,22,11,'#ffd23f'); hexa(s,11,8,'#ff5d73'); s.save('g_hexa')
s=S(); s.part('rr',[1,1,30,30],'#eae4ff')
def arrow(pts,c): s.part('p',pts,c)
arrow([(9,3),(15,10),(11,10),(11,18),(7,18),(7,10),(3,10)],'#7a4ddb'); arrow([(29,9),(22,15),(22,11),(15,11),(15,7),(22,7),(22,3)],'#f2455b'); arrow([(23,29),(17,22),(21,22),(21,15),(25,15),(25,22),(29,22)],'#1f9e89'); arrow([(3,25),(10,19),(10,23),(17,23),(17,27),(10,27),(10,30)],'#f2a33a'); s.save('g_arrows')
# ---- UI icons 24
def I(n,fn):
    s=S(24); fn(s); s.save(n,6)
I('i_home',lambda s:(s.part('r',[5,11,18,21],'#ffe2a8'),s.part('p',[(1,12),(11,2),(12,2),(22,12)],'#f2455b'),s.part('r',[9,15,14,21],'#8f5128')))
I('i_games',lambda s:[s.part('rr',[x,y,x+8,y+8],c) for x,y,c in ((2,2,'#ff5d73'),(13,2,'#ffd23f'),(2,13,'#3aa7f0'),(13,13,'#8bd646'))])
I('i_daily',lambda s:(s.part('rr',[2,4,21,21],'#fff4dd'),s.part('r',[2,4,21,9],'#f2455b'),s.part('r',[6,1,7,6],'#b8c4d8'),s.part('r',[16,1,17,6],'#b8c4d8'),s.part('p',[(12,11),(14,14),(17,14),(14,16),(15,20),(12,17),(8,20),(10,16),(7,14),(10,14)],'#ffb52e',line=False)))
I('i_pet',lambda s:(s.part('e',[6,11,17,21],'#ff9db5'),[s.part('e',[x,y,x+4,y+5],'#ff9db5') for x,y in ((2,8),(6,2),(13,2),(17,8))]))
def gear(s):
    for x,y in ((10,1),(10,19),(1,10),(19,10),(4,4),(16,4),(4,16),(16,16)): s.part('r',[x,y,x+3,y+3],'#b8c4d8')
    s.part('e',[4,4,19,19],'#b8c4d8'); s.part('e',[9,9,14,14],'#5a5478',shade=False)
I('i_gear',gear)
I('i_fire',lambda s:(s.part('p',[(12,1),(14,7),(19,10),(19,17),(15,22),(8,22),(4,17),(5,11),(8,8),(9,12),(11,9)],'#ff7a1a'),s.part('p',[(12,12),(15,17),(13,21),(10,21),(8,17)],'#ffd23f',line=False)))
I('i_lock',lambda s:(s.part('e',[6,2,17,15],'#b8c4d8'),s.part('e',[9,5,14,12],'#6b5b7a',shade=False),s.part('rr',[3,10,20,21],'#ffc62e'),s.rect([11,13,12,17],'#2e1c34')))
I('i_shield',lambda s:(s.part('p',[(3,3),(20,3),(20,12),(12,22),(11,22),(3,12)],'#3aa7f0'),s.dot([(7,11),(8,12),(9,13),(10,13),(11,12),(12,11),(13,10),(14,9),(15,8)],'#ffffff')))
I('i_sound',lambda s:(s.part('p',[(3,9),(7,9),(12,4),(12,20),(7,15),(3,15)],'#b8c4d8'),s.rect([15,9,16,15],'#3aa7f0'),s.rect([19,6,20,18],'#3aa7f0')))
I('i_music',lambda s:(s.part('r',[9,3,19,6],'#b06cff'),s.part('r',[9,5,11,17],'#b06cff'),s.part('r',[17,5,19,15],'#b06cff'),s.part('e',[4,15,11,20],'#b06cff'),s.part('e',[12,13,19,18],'#b06cff')))
I('i_vibe',lambda s:(s.part('rr',[7,3,16,20],'#8bd646'),s.rect([9,5,14,16],'#e9fff5'),s.rect([3,7,4,16],'#2e1c34'),s.rect([19,7,20,16],'#2e1c34')))
I('i_bell',lambda s:(s.part('p',[(10,3),(13,3),(18,8),(18,15),(21,18),(2,18),(5,15),(5,8)],'#ffc62e'),s.part('e',[9,18,14,22],'#ffc62e')))
I('i_help',lambda s:(s.part('e',[2,2,21,21],'#3aa7f0'),s.rect([9,6,14,7],'#ffffff'),s.rect([13,7,15,11],'#ffffff'),s.rect([11,11,13,14],'#ffffff'),s.rect([11,16,13,18],'#ffffff')))
I('i_play',lambda s:s.part('p',[(6,3),(21,12),(6,21)],'#ffffff',shade=False))
# crate
def crate(name,a,b):
    s=S(48); s.part('rr',[6,20,42,44],a,noise=0.15).part('p',[(5,21),(8,9),(14,6),(34,6),(40,9),(43,21)],a)
    s.part('r',[5,19,43,24],b).part('r',[11,7,15,43],b).part('r',[33,7,37,43],b).part('rr',[20,17,28,29],'#ffd23f'); s.rect([23,21,25,25],'#2e1c34')
    spark(s,3,7,'#ffe27a'); spark(s,45,12,'#ffffff'); s.save(name,6)
crate('crate','#b9723a','#8a93a8'); crate('crate_star','#7a4ddb','#ffc62e')
# room background
W,H=130,112
r=Image.new('RGB',(W,H),hx('#6fb7c9')); d=ImageDraw.Draw(r)
for x in range(0,W,10): d.rectangle([x,0,x+4,78],fill=hx('#66adc0'))
for x in range(5,W,20):
    for y in range(6,76,18): d.point([(x,y),(x-1,y+1),(x+1,y+1),(x,y+2)],fill=hx('#a9dbe4'))
d.rectangle([9,13,41,45],fill=INK); d.rectangle([11,15,39,43],fill=hx('#2d3575')); d.rectangle([24,15,25,43],fill=hx('#f4e3c1')); d.rectangle([11,28,39,29],fill=hx('#f4e3c1'))
d.ellipse([29,18,36,25],fill=hx('#ffe9a0'))
for p in ((14,19),(19,24),(16,36),(33,35),(21,40)): d.point(p,fill=(255,255,255))
d.rectangle([92,30,122,33],fill=hx('#8a5530')); d.rectangle([92,34,122,34],fill=INK)
for x,c in ((95,'#f2455b'),(99,'#ffd23f'),(103,'#8bd646'),(107,'#b06cff')): d.rectangle([x,19,x+2,29],fill=hx(c))
d.rectangle([113,24,119,29],fill=hx('#c96f4a')); d.ellipse([111,16,121,25],fill=hx('#4fa85a'))
d.rectangle([0,78,W,H],fill=hx('#a96a3c')); d.rectangle([0,78,W,79],fill=hx('#5e3620'))
for y in range(86,H,8):
    d.line([0,y,W,y],fill=hx('#86502d'))
    for x in range((y*7)%31,W,31): d.line([x,y-7,x,y],fill=hx('#86502d'))
for _ in range(500):
    x,y=random.randrange(W),random.randrange(80,H); d.point((x,y),fill=hx('#b97a48'))
d.ellipse([28,88,102,108],fill=hx('#e8607a'),outline=INK); d.ellipse([36,91,94,105],outline=hx('#ffd0d8'))
r.resize((W*3,H*3),Image.NEAREST).save(OUT+'/room.png')
def tex(name,base,var,n=32,grain=False):
    t=Image.new('RGB',(n,n),hx(base)); d=ImageDraw.Draw(t)
    if grain:
        for y in range(3,n,7):
            for x in range(n):
                if random.random()<0.7: d.point((x,y+(1 if (x//6)%2 else 0)),fill=hx(var))
    for _ in range(n*n//14): d.point((random.randrange(n),random.randrange(n)),fill=hx(var))
    t.resize((n*3,n*3),Image.NEAREST).save(f'{OUT}/{name}.png')
tex('t_night','#2b2150','#342963'); tex('t_wood','#8a5530','#764626',grain=True); tex('t_paper','#fff1d6','#f4e0ba')

r_=Image.open(OUT+'/room.png'); r_.crop((0,141,r_.width,r_.height)).save(OUT+'/room_low.png')
