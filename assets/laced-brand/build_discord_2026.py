from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops, ImageEnhance
import math, random, os, zipfile

ROOT = os.path.dirname(__file__)
OUT = os.path.join(ROOT, 'Discord 14 Boost Pack')
os.makedirs(OUT, exist_ok=True)
L = Image.open(os.path.join(ROOT, 'source-chrome-L.png')).convert('RGBA')
P = Image.open(os.path.join(ROOT, 'source-jupiter.png')).convert('RGBA')

def fit(im, size):
    box = im.getchannel('A').getbbox()
    im = im.crop(box)
    im.thumbnail((size,size), Image.Resampling.LANCZOS)
    return im

def base(size, seed=8):
    w,h=size
    im=Image.new('RGBA',size,(3,4,7,255))
    d=ImageDraw.Draw(im,'RGBA')
    rng=random.Random(seed)
    for i in range(125):
        x=rng.randrange(w); y=rng.randrange(h)
        if y<48 and h==540: continue
        a=rng.choice([20,30,42,55,70]); r=rng.choice([0,0,0,1])
        d.ellipse((x-r,y-r,x+r,y+r),fill=(210,221,239,a))
    return im

def chrome_icon(t):
    w=512
    im=base((w,w),12)
    # A quiet radial halo reinforces the chrome letter without adding a second logo.
    halo=Image.new('RGBA',(w,w)); hd=ImageDraw.Draw(halo,'RGBA')
    for r in range(194,60,-6):
        a=max(0,int((194-r)*0.17))
        hd.ellipse((256-r,256-r,256+r,256+r),fill=(104,119,144,a))
    halo=halo.filter(ImageFilter.GaussianBlur(25))
    im=Image.alpha_composite(im,halo)
    mark=fit(L,420)
    x=(w-mark.width)//2; y=(w-mark.height)//2 + round(3*math.sin(t*2*math.pi))
    mask=mark.getchannel('A')
    shadow=Image.new('RGBA',(w,w));shadow.paste((192,203,220,130),(x,y,x+mark.width,y+mark.height),mask)
    shadow=shadow.filter(ImageFilter.GaussianBlur(19))
    im=Image.alpha_composite(im,shadow)
    mark=ImageEnhance.Brightness(mark).enhance(1+0.10*math.sin(t*2*math.pi))
    im.alpha_composite(mark,(x,y))
    # One broad reflected light travels across the metal. Its alpha is clipped
    # to the actual L silhouette, so it never floats across the background.
    sweep=Image.new('L',mark.size); px=sweep.load()
    center=-140+(mark.width+280)*t
    for yy in range(mark.height):
        for xx in range(mark.width):
            distance=abs(xx + yy*0.23-center)
            px[xx,yy]=int(max(0,176*(1-distance/57)))
    sweep=ImageChops.multiply(sweep,mask)
    light=Image.new('RGBA',mark.size,(245,248,255,0));light.putalpha(sweep)
    im.alpha_composite(light,(x,y))
    return im.convert('RGB')

def server_banner(t):
    w,h=960,540
    im=base((w,h),22)
    planet=fit(P,655)
    # Texture remains circular; this is a uniform scale, never a squeeze.
    im.alpha_composite(planet,(520,105))
    veil=Image.new('RGBA',(w,h)); vd=ImageDraw.Draw(veil,'RGBA')
    vd.rectangle((0,0,410,h),fill=(3,4,7,58))
    vd.rectangle((0,0,w,58),fill=(3,4,7,135))
    im=Image.alpha_composite(im,veil)
    # A thin moving light line echoes the ring material, no generic orbit art.
    line=Image.new('RGBA',(w,h));ld=ImageDraw.Draw(line,'RGBA')
    yy=398+int(4*math.sin(t*2*math.pi))
    ld.line((0,yy,520,yy-55),fill=(195,209,233,49),width=2)
    line=line.filter(ImageFilter.GaussianBlur(2))
    im=Image.alpha_composite(im,line)
    return im.convert('RGB')

def font(sz,bold=False):
    paths=[r'C:\Windows\Fonts\montserrat.ttf',r'C:\Windows\Fonts\arialbd.ttf' if bold else r'C:\Windows\Fonts\arial.ttf']
    for path in paths:
        if os.path.exists(path):return ImageFont.truetype(path,sz)
    return ImageFont.load_default()

def promo():
    w,h=1600,400
    im=base((w,h),26)
    p=fit(P,510)
    im.alpha_composite(p,(1100,-49))
    lm=fit(L,215)
    im.alpha_composite(lm,(65,90))
    d=ImageDraw.Draw(im)
    d.line((318,107,318,303),fill=(128,139,156),width=2)
    d.text((366,114),'LACED',font=font(76,True),fill=(245,247,251))
    d.text((371,225),'discord.gg/lacedhub',font=font(42),fill=(185,194,210))
    d.line((372,284,865,284),fill=(120,132,151),width=2)
    return im.convert('RGB')

def save_gif(frames,path,duration=75):
    # Quantize to a shared palette so chrome does not flicker between frames.
    palette=frames[0].quantize(colors=192,method=Image.Quantize.MEDIANCUT)
    q=[f.quantize(palette=palette,dither=Image.Dither.NONE) for f in frames]
    q[0].save(path,save_all=True,append_images=q[1:],duration=duration,loop=0,optimize=True,disposal=2)

icon_frames=[chrome_icon(i/32) for i in range(32)]
icon_frames[0].save(os.path.join(OUT,'laced-L-icon-static.png'))
save_gif(icon_frames,os.path.join(OUT,'laced-L-icon-animated.gif'),90)
icon_frames[0].save(os.path.join(OUT,'laced-L-icon-animated.webp'),save_all=True,append_images=icon_frames[1:],duration=90,loop=0,quality=92,method=6)
banner_frames=[server_banner(i/24) for i in range(24)]
banner_frames[0].save(os.path.join(OUT,'laced-server-banner-960x540.png'))
save_gif(banner_frames,os.path.join(OUT,'laced-server-banner-animated.gif'),100)
promo().save(os.path.join(OUT,'laced-invite-banner-1600x400.png'))
sheet=Image.new('RGB',(1024,768),(13,14,18))
for j,i in enumerate((0,8,16,24)):
    sheet.paste(icon_frames[i].resize((256,256)),(j*256,0))
sheet.paste(banner_frames[0].resize((640,360)),(0,300))
sheet.paste(promo().resize((480,120)),(544,580))
sheet.save(os.path.join(OUT,'preview-contact-sheet.jpg'),quality=90)
with open(os.path.join(OUT,'README.txt'),'w',encoding='utf-8') as f:
    f.write('LACED DISCORD 14 BOOST PACK\n\nAnimated L-only icon: laced-L-icon-animated.gif\nStatic L-only icon: laced-L-icon-static.png\nDiscord server banner: laced-server-banner-animated.gif (or PNG)\nSocial/invite banner with URL: laced-invite-banner-1600x400.png\n\nThe server banner intentionally has no text so the Discord server title stays readable. The invite URL appears in the shareable banner. No assets were uploaded.\n')
with zipfile.ZipFile(os.path.join(ROOT,'Laced-Discord-14-Boost-Pack.zip'),'w',zipfile.ZIP_DEFLATED) as z:
    for name in os.listdir(OUT):
        z.write(os.path.join(OUT,name),arcname=name)
print(OUT)
