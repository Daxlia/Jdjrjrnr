"""Suoni e musica sintetizzati (chiptune). Uso: python3 tools/sfx.py"""
import math, os, random, struct, wave
R=22050
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','audio')
os.makedirs(OUT,exist_ok=True); random.seed(3)
def tone(f,d,v=0.5,shape='sq',f2=None,a=0.004):
    n=int(R*d); out=[]; ph=0.0
    for i in range(n):
        t=i/n; fr=f+((f2 or f)-f)*t; ph+=fr/R; x=ph%1
        s = (1 if x<0.5 else -1)*0.6 if shape=='sq' else (4*abs(x-0.5)-1) if shape=='tri' else math.sin(2*math.pi*x) if shape=='sin' else random.uniform(-1,1)
        out.append(s*v*min(1,i/(R*a))*(1-t)**1.6)
    return out
def seq(*parts):
    o=[]
    for p in parts: o+=p
    return o
def mix(buf,at,s):
    i=int(at*R)
    if len(buf)<i+len(s): buf+= [0.0]*(i+len(s)-len(buf))
    for k,x in enumerate(s): buf[i+k]+=x
def save(name,s):
    with wave.open(f'{OUT}/{name}.wav','wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(R)
        w.writeframes(b''.join(struct.pack('<h',int(max(-1,min(1,x))*30000)) for x in s))
N=lambda m:440*2**((m-69)/12)
save('tap',tone(N(76),0.06,0.35,'tri'))
save('pop',tone(N(64),0.1,0.5,'sin',N(84)))
save('move',tone(N(60),0.12,0.35,'tri',N(72)))
save('bad',seq(tone(N(52),0.14,0.45,'sq',N(48)),tone(N(45),0.28,0.45,'sq',N(38))))
save('win',seq(*[tone(N(m),0.09,0.4) for m in (72,76,79)],tone(N(84),0.45,0.45)))
save('eat',seq(*[tone(N(50),0.07,0.6,'noise')+tone(N(55),0.05,0.3,'tri')+[0.0]*int(R*0.05) for _ in range(3)]))
save('pet',seq(tone(N(79),0.09,0.35,'sin',N(86)),tone(N(83),0.14,0.35,'sin',N(91))))
save('shake',tone(N(40),0.16,0.5,'noise')+[0.0]*800)
save('open',seq(tone(N(48),0.25,0.4,'noise'),*[tone(N(m),0.07,0.4) for m in (72,79,84,88)],tone(N(91),0.5,0.4,'tri')))
# musica: 8 battute allegre in do maggiore
m=[]; beat=60/108
chords=[(48,[60,64,67]),(45,[57,60,64]),(41,[53,57,60]),(43,[55,59,62])]*2
mel=[76,79,81,79, 76,72,74,76, 77,76,72,69, 71,74,79,74, 76,79,84,81, 79,76,72,76, 77,81,79,77, 74,71,72,0]
for i,(bass,ch) in enumerate(chords):
    t=i*4*beat
    for b in range(4):
        mix(m,t+b*beat,tone(N(bass if b%2==0 else bass+7),beat*0.8,0.22,'tri'))
        mix(m,t+b*beat+beat/2,tone(6000,0.03,0.05,'noise'))
        for n in ch: mix(m,t+b*beat+beat/2,tone(N(n),beat*0.35,0.05))
        n=mel[i*4+b]
        if n: mix(m,t+b*beat,tone(N(n),beat*0.9,0.13,'tri',a=0.02))
save('music',m[:int(32*beat*R)])
