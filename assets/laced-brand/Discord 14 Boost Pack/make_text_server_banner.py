from PIL import Image, ImageDraw, ImageFont
import os, random

ROOT=os.path.dirname(__file__)
SRC=os.path.dirname(ROOT)
W,H=960,540
canvas=Image.new('RGBA',(W,H),(3,4,7,255))
d=ImageDraw.Draw(canvas,'RGBA')
rng=random.Random(33)
for _ in range(75):
    x,y=rng.randrange(W),rng.randrange(H)
    d.ellipse((x,y,x+1,y+1),fill=(193,204,220,rng.randrange(25,80)))

def cut(path,box):
    im=Image.open(path).convert('RGBA')
    im=im.crop(im.getchannel('A').getbbox())
    im.thumbnail(box,Image.Resampling.LANCZOS)
    return im

planet=cut(os.path.join(SRC,'source-jupiter.png'),(460,460))
canvas.alpha_composite(planet,(700,85))
# A dark wash keeps the word and URL legible when Discord crops the banner.
wash=Image.new('RGBA',(W,H))
ImageDraw.Draw(wash,'RGBA').rectangle((0,0,720,H),fill=(3,4,7,80))
canvas=Image.alpha_composite(canvas,wash)
letter=cut(os.path.join(SRC,'source-chrome-L.png'),(210,210))
canvas.alpha_composite(letter,(72,170))
d=ImageDraw.Draw(canvas)
font_dir=r'C:\Windows\Fonts'
headline=ImageFont.truetype(os.path.join(font_dir,'arialbd.ttf'),70)
sub=ImageFont.truetype(os.path.join(font_dir,'arial.ttf'),35)
d.line((300,179,300,360),fill=(143,153,170),width=2)
d.text((338,190),'LACED',font=headline,fill=(246,248,252))
d.text((342,285),'discord.gg/lacedhub',font=sub,fill=(193,201,214))
d.line((342,336,685,336),fill=(113,125,145),width=2)
canvas.convert('RGB').save(os.path.join(ROOT,'laced-server-banner-WITH-TEXT-960x540.png'))
print(os.path.join(ROOT,'laced-server-banner-WITH-TEXT-960x540.png'))
