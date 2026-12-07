from PIL import Image, ImageDraw, ImageFilter, ImageChops
import math, os, random, zipfile

HERE=os.path.dirname(__file__)
SOURCE=os.path.join(os.path.dirname(HERE),'source-chrome-L.png')
SIZE=512
COUNT=48
rng=random.Random(63)
stars=[(rng.randrange(SIZE),rng.randrange(SIZE),rng.uniform(0.55,1.55),rng.random(),rng.randint(1,3)) for _ in range(78)]
source=Image.open(SOURCE).convert('RGBA')
source=source.crop(source.getchannel('A').getbbox())
source.thumbnail((405,405),Image.Resampling.LANCZOS)
sx=(SIZE-source.width)//2
sy=(SIZE-source.height)//2
frames=[]

for i in range(COUNT):
    t=i/COUNT
    bg=Image.new('RGBA',(SIZE,SIZE),(2,3,7,255))
    glow=Image.new('RGBA',(SIZE,SIZE))
    gd=ImageDraw.Draw(glow,'RGBA')
    sharp=Image.new('RGBA',(SIZE,SIZE))
    d=ImageDraw.Draw(sharp,'RGBA')

    # Different phase and speed per star keeps the field visibly alive.
    for x0,y0,speed,phase,r in stars:
        x=(x0+30*speed*t)%SIZE
        y=(y0-13*speed*t)%SIZE
        pulse=(0.5+0.5*math.sin(2*math.pi*(t*(1.3+speed)+phase)))**2
        a=int(80+175*pulse)
        radius=r+(2 if pulse>0.91 and r>1 else 0)
        gd.ellipse((x-2*radius,y-2*radius,x+2*radius,y+2*radius),fill=(162,181,222,int(a*.31)))
        d.ellipse((x-radius,y-radius,x+radius,y+radius),fill=(226,235,255,a))
        if pulse>0.87 and r>=2:
            arm=radius*3
            d.line((x-arm,y,x+arm,y),fill=(211,225,255,int(a*.62)),width=1)
            d.line((x,y-arm,x,y+arm),fill=(211,225,255,int(a*.62)),width=1)

    # Three short meteors move at different moments, all behind the L.
    for start,yy,length in ((0.05,108,85),(0.39,370,74),(0.72,230,92)):
        u=(t-start)%1
        if u<0.25:
            x=-100+700*u/.25
            y=yy+25*u/.25
            a=int(240*math.sin(math.pi*u/.25))
            d.line((x-length,y-14,x,y),fill=(224,234,255,a),width=3)
            gd.line((x-length,y-14,x,y),fill=(175,201,255,int(a*.7)),width=12)
            d.ellipse((x-3,y-3,x+3,y+3),fill=(255,255,255,a))

    # One pronounced flare beats on the loop; it is part of the star field.
    flare=0.5+0.5*math.cos(2*math.pi*(t-0.57))
    flare=flare**10
    fx,fy=432,112
    arm=11+int(18*flare)
    fa=int(110+145*flare)
    gd.ellipse((fx-21,fy-21,fx+21,fy+21),fill=(185,205,255,int(fa*.7)))
    d.line((fx-arm,fy,fx+arm,fy),fill=(237,243,255,fa),width=2)
    d.line((fx,fy-arm,fx,fy+arm),fill=(237,243,255,fa),width=2)
    d.ellipse((fx-3,fy-3,fx+3,fy+3),fill=(255,255,255,fa))

    bg=Image.alpha_composite(bg,glow.filter(ImageFilter.GaussianBlur(6)))
    bg=Image.alpha_composite(bg,sharp)
    shadow=Image.new('RGBA',(SIZE,SIZE))
    shadow.paste((176,193,225,145),(sx,sy,sx+source.width,sy+source.height),source.getchannel('A'))
    bg=Image.alpha_composite(bg,shadow.filter(ImageFilter.GaussianBlur(14)))
    bg.alpha_composite(source,(sx,sy))
    # The missing chrome glare: a soft reflection followed by a narrow hot edge.
    # Both layers are clipped to the L alpha; no floating crosshair or background beam.
    phase=(t*1.15)%1.0
    sweep_x=-140+620*phase
    dark_mask=Image.new('L',source.size)
    ImageDraw.Draw(dark_mask).line((sweep_x-137,source.height+45,sweep_x+88,-45),fill=105,width=24)
    dark_mask=ImageChops.multiply(dark_mask,source.getchannel('A'))
    shade=Image.new('RGBA',source.size,(10,16,28,0))
    shade.putalpha(dark_mask)
    bg.alpha_composite(shade,(sx,sy))
    glare_mask=Image.new('L',source.size)
    gm=ImageDraw.Draw(glare_mask)
    gm.line((sweep_x-115,source.height+45,sweep_x+110,-45),fill=125,width=72)
    glare_mask=glare_mask.filter(ImageFilter.GaussianBlur(18))
    gm=ImageDraw.Draw(glare_mask)
    gm.line((sweep_x-115,source.height+45,sweep_x+110,-45),fill=245,width=17)
    glare_mask=ImageChops.multiply(glare_mask,source.getchannel('A'))
    reflection=Image.new('RGBA',source.size,(246,249,255,0))
    reflection.putalpha(glare_mask)
    bg.alpha_composite(reflection,(sx,sy))
    frames.append(bg.convert('RGB'))

palette=frames[0].quantize(colors=220,method=Image.Quantize.MEDIANCUT)
indexed=[f.quantize(palette=palette,dither=Image.Dither.NONE) for f in frames]
gif=os.path.join(HERE,'laced-L-icon-STARS-GLARE-animated.gif')
indexed[0].save(gif,save_all=True,append_images=indexed[1:],duration=80,loop=0,optimize=True,disposal=2)
frames[0].save(os.path.join(HERE,'laced-L-icon-STARS-GLARE-static.png'))
frames[0].save(os.path.join(HERE,'laced-L-icon-STARS-GLARE-animated.webp'),save_all=True,append_images=frames[1:],duration=80,loop=0,quality=90,method=6)
sheet=Image.new('RGB',(1024,768),(14,15,20))
for j,idx in enumerate((0,8,16,24,32,40)):
    sheet.paste(frames[idx].resize((256,256),Image.Resampling.LANCZOS),((j%4)*256,(j//4)*256))
sheet.save(os.path.join(HERE,'laced-L-icon-STARS-GLARE-contact.jpg'),quality=92)
print(gif)
