import json, subprocess, glob
from PIL import Image, ImageDraw, ImageFont, ImageFilter
F='/home/user/catat-uang/assets/fonts/'
W,H=1080,1920
PW,PH=660,1378  # phone size (824x1720 scaled)
PX,PY=(W-PW)//2,250
marks=json.load(open('/tmp/vid/marks.json'))
dur=[8.359,9.796,9.326,11.729,7.001,5.721,7.236]
starts=[marks['s1']+0.3,marks['s2']+0.3,marks['s3'],marks['s4'],marks['s5'],marks['s6']+0.3,marks['s7']]
GAP=0.3; OUTRO=1.0
seg=[d+GAP for d in dur]; seg[-1]+=OUTRO
label=['Kenalan dulu yuk','Tanpa akun, data di HP','Catat jajan 3 ketukan','Tagihan & cicilan','Anggaran per kategori','Rekap pengeluaran','Ganti warna sesukamu']
teks=["Haii guys! Kenalin, ini Catat Uang. Aplikasi buat nyatet duit kamu, biar akhir bulan nggak tiba-tiba boncos!",
"Nggak perlu daftar akun, semua datamu aman di HP sendiri. Terus ada Koko, bestie koin yang bakal nemenin kamu. Gemes kan?",
"Mau nyatet jajan? Tekan Catat, ketik nominalnya, pilih kategori, terus simpan. Tiga ketukan doang, beres!",
"Punya cicilan atau tagihan? Masukin sekali aja, nanti kamu diingetin H-3, H-1, sama pas hari H. Udah bayar? Tinggal pencet Sudah bayar.",
"Biar nggak kalap checkout, pasang anggaran per kategori. Kalau udah mau habis, Koko langsung ngingetin kamu.",
"Penasaran duitmu kabur ke mana aja? Buka Rekap, langsung kelihatan semuanya.",
"Warnanya juga bisa kamu ganti sesuka hati. Yuk, mulai catat dari sekarang. Dompet aman, hati tenang!"]

# background
bg=Image.new('RGB',(W,H))
d=ImageDraw.Draw(bg)
for y in range(H):
    t=y/H; a=(14,159,136); b=(8,60,58)
    d.line([(0,y),(W,y)],fill=tuple(int(a[i]*(1-t)+b[i]*t) for i in range(3)))
# blobs
ov=Image.new('RGBA',(W,H),(0,0,0,0)); od=ImageDraw.Draw(ov)
od.ellipse((-200,-150,420,470),fill=(255,214,80,70)); od.ellipse((760,1500,1300,2040),fill=(255,255,255,40))
bg=Image.alpha_composite(bg.convert('RGBA'),ov.filter(ImageFilter.GaussianBlur(60)))
d=ImageDraw.Draw(bg)
fb=ImageFont.truetype(F+'PlusJakartaSans-Bold.ttf',70); fm=ImageFont.truetype(F+'PlusJakartaSans-SemiBold.ttf',34)
d.text((W//2,95),'Catat Uang',font=fb,fill='white',anchor='mm')
d.text((W//2,165),'tutorial singkat · 1 menit',font=fm,fill=(255,230,140),anchor='mm')
# shadow
sh=Image.new('RGBA',(W,H),(0,0,0,0)); sd=ImageDraw.Draw(sh)
sd.rounded_rectangle((PX-6,PY+10,PX+PW+6,PY+PH+22),radius=60,fill=(0,0,0,120))
bg=Image.alpha_composite(bg,sh.filter(ImageFilter.GaussianBlur(25)))
d=ImageDraw.Draw(bg)
d.rounded_rectangle((PX-12,PY-12,PX+PW+12,PY+PH+12),radius=58,fill=(20,24,24))
bg.convert('RGB').save('/tmp/vid/bg.png')
m=Image.new('L',(PW,PH),0); ImageDraw.Draw(m).rounded_rectangle((0,0,PW-1,PH-1),radius=46,fill=255); m.save('/tmp/vid/mask.png')

# ASS
def ts(s):
    h=int(s//3600); m_=int(s%3600//60); return f"{h}:{m_:02d}:{s%60:05.2f}"
ass=["[Script Info]","ScriptType: v4.00+","PlayResX: 1080","PlayResY: 1920","",
"[V4+ Styles]","Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding",
"Style: Cap,Plus Jakarta Sans,58,&H00FFFFFF,&H0050D6FF,&H00202020,&H64000000,1,0,0,0,100,100,0,0,1,6,2,2,70,70,150,1",
"Style: Lbl,Plus Jakarta Sans,40,&H00202020,&H00FFFFFF,&H0050D6FF,&H00000000,1,0,0,0,100,100,0,0,3,14,0,8,0,0,1658,1",
"Style: Out,Plus Jakarta Sans,46,&H00FFFFFF,&H00FFFFFF,&H00202020,&H00000000,1,0,0,0,100,100,0,0,1,4,0,5,60,60,0,1","",
"[Events]","Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text"]
t=0
for i in range(7):
    a,b=t,t+dur[i]+GAP
    ass.append(f"Dialogue: 0,{ts(a)},{ts(b)},Lbl,,0,0,0,,{{\\fad(150,0)}}{i+1}. {label[i]}")
    words=teks[i].split(); chunks=[]; cur=[]
    for w in words:
        cur.append(w)
        if len(' '.join(cur))>=22 or w[-1] in '.!?,': chunks.append(' '.join(cur)); cur=[]
    if cur: chunks.append(' '.join(cur))
    # merge tiny chunks
    mc=[]
    for c in chunks:
        if mc and len(mc[-1])+len(c)<26: mc[-1]+=' '+c
        else: mc.append(c)
    tot=sum(len(c)+3 for c in mc); x=a+0.05
    for c in mc:
        dd=dur[i]*(len(c)+3)/tot
        hi=c.upper() if False else c
        ass.append(f"Dialogue: 1,{ts(x)},{ts(x+dd if c!=mc[-1] else b)},Cap,,0,0,0,,{{\\fscx90\\fscy90\\t(0,120,\\fscx100\\fscy100)}}{hi}")
        x+=dd
    t=b
o=t; t=t+OUTRO
pass
open('/tmp/vid/sub.ass','w').write('\n'.join(ass)+'\n')

V=glob.glob('/tmp/vid/rek/*.webm')[0]
fc=[]
for i in range(7):
    fc.append(f"[0:v]trim=start={starts[i]:.3f}:duration={seg[i]:.3f},setpts=PTS-STARTPTS,fps=30,crop=412:860:0:0,scale={PW}:{PH}:flags=lanczos[v{i}]")
fc.append(''.join(f'[v{i}]' for i in range(7))+'concat=n=7:v=1:a=0[ph]')
fc.append("[2:v]format=gray[mk];[ph]format=yuva420p[pa];[pa][mk]alphamerge[pr]")
fc.append(f"[1:v][pr]overlay={PX}:{PY}:shortest=1[c]")
total=sum(seg)
fc.append(f"[c]subtitles=/tmp/vid/sub.ass:fontsdir={F}[vo]")
# outro: dim phone at end
fc[-1]=f"[c]subtitles=/tmp/vid/sub.ass:fontsdir={F}[vo]"
for i in range(7):
    fc.append(f"[{3+i}:a]aresample=44100,apad=pad_dur={seg[i]-dur[i]:.3f},atrim=duration={seg[i]:.3f}[a{i}]")
fc.append(''.join(f'[a{i}]' for i in range(7))+'concat=n=7:v=0:a=1,loudnorm=I=-15:TP=-1.5[ao]')
cmd=['ffmpeg','-y','-v','error','-i',V,'-loop','1','-t',f'{total:.2f}','-i','/tmp/vid/bg.png','-loop','1','-t',f'{total:.2f}','-i','/tmp/vid/mask.png']
for i in range(7): cmd+=['-i',f'/tmp/vid/audio/{i+1}.mp3']
cmd+=['-filter_complex',';'.join(fc),'-map','[vo]','-map','[ao]','-c:v','libx264','-preset','medium','-crf','21','-pix_fmt','yuv420p','-r','30','-c:a','aac','-b:a','160k','-movflags','+faststart','-t',f'{total:.2f}','/tmp/vid/tutorial.mp4']
print('total',total)
subprocess.run(cmd,check=True)
