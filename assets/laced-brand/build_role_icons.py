from PIL import Image, ImageDraw, ImageFont, ImageFilter
import os, zipfile

ROOT=os.path.dirname(__file__)
OUT=os.path.join(ROOT,'Discord Role Icons')
os.makedirs(OUT,exist_ok=True)

ROLES=[
 ('Buyer','buyer',(226,188,111)),('Temp','temp',(154,164,183)),
 ('Member','member',(205,214,228)),('GiveawayBot','giveaway_bot',(177,194,223)),
 ('Server Booster','server_booster',(238,117,225)),('Mk','mk',(244,246,251)),
 ('Laced hub','laced_hub',(224,231,242)),('Honeypot','honeypot',(224,183,101)),
 ('Luarmor','luarmor',(174,195,233)),('VoiceMaster','voicemaster',(163,208,228)),
 ('Ticket Tool','ticket_tool',(197,203,225)),('carl-bot','carl_bot',(164,174,196)),
]

def make(role,key,color):
    im=Image.new('RGBA',(256,256))
    glow=Image.new('RGBA',(256,256))
    gd=ImageDraw.Draw(glow)
    gd.rounded_rectangle((19,19,237,237),radius=58,outline=(*color,105),width=16)
    im.alpha_composite(glow.filter(ImageFilter.GaussianBlur(11)))
    d=ImageDraw.Draw(im)
    d.rounded_rectangle((19,19,237,237),radius=58,fill=(12,15,22,244),outline=(*color,235),width=10)
    c=(*color,255)
    line=lambda points,w=15: d.line(points,fill=c,width=w,joint='curve')
    if key=='buyer':
        d.rounded_rectangle((77,99,179,188),radius=11,outline=c,width=15)
        d.arc((100,65,156,132),180,360,fill=c,width=15)
        d.ellipse((116,126,140,150),fill=c)
    elif key=='temp':
        d.ellipse((71,70,185,184),outline=c,width=15)
        line((128,89,128,131,154,146),13)
        d.ellipse((117,119,139,141),fill=c)
    elif key=='member':
        d.ellipse((105,68,151,114),fill=c)
        d.rounded_rectangle((80,123,176,182),radius=32,fill=c)
    elif key=='giveaway_bot':
        d.rounded_rectangle((69,116,187,184),radius=9,outline=c,width=13)
        d.rounded_rectangle((62,100,194,124),radius=6,fill=c)
        d.rectangle((119,100,138,184),fill=c)
        d.arc((76,60,131,119),10,210,fill=c,width=13)
        d.arc((126,60,181,119),330,170,fill=c,width=13)
    elif key=='server_booster':
        d.polygon([(132,62),(164,110),(135,160),(107,160),(92,116)],fill=c)
        d.ellipse((117,94,141,118),fill=(26,19,32,255))
        d.polygon([(92,137),(65,160),(104,157)],fill=c)
        d.polygon([(148,136),(188,160),(143,159)],fill=c)
        d.polygon([(120,167),(128,195),(137,167)],fill=(255,216,245,255))
    elif key=='mk':
        d.polygon([(66,99),(93,131),(128,79),(162,131),(191,99),(178,180),(78,180)],fill=c)
        d.ellipse((120,60,136,76),fill=c)
        d.rounded_rectangle((77,183,179,194),radius=5,fill=c)
    elif key=='laced_hub':
        l=Image.open(os.path.join(ROOT,'source-chrome-L.png')).convert('RGBA')
        l=l.crop(l.getchannel('A').getbbox())
        l.thumbnail((147,147),Image.Resampling.LANCZOS)
        im.alpha_composite(l,((256-l.width)//2,(256-l.height)//2+1))
    elif key=='honeypot':
        d.polygon([(128,68),(180,98),(180,158),(128,188),(76,158),(76,98)],outline=c,width=13)
        d.polygon([(128,99),(150,112),(150,142),(128,155),(106,142),(106,112)],fill=c)
    elif key=='luarmor':
        d.arc((91,60,165,138),180,360,fill=c,width=16)
        d.rounded_rectangle((77,111,179,189),radius=14,fill=c)
        d.ellipse((119,135,137,153),fill=(17,24,36,255))
        d.polygon([(124,150),(132,150),(136,171),(120,171)],fill=(17,24,36,255))
    elif key=='voicemaster':
        d.rounded_rectangle((108,67,148,147),radius=21,fill=c)
        d.arc((86,86,170,170),0,180,fill=c,width=14)
        line((128,163,128,189),12)
        line((104,190,152,190),12)
    elif key=='ticket_tool':
        d.polygon([(66,83),(96,83),(108,94),(120,83),(190,83),(190,117),(178,128),(190,139),(190,174),(120,174),(108,163),(96,174),(66,174),(66,140),(78,128),(66,116)],outline=c,width=13)
        for y in (107,129,151): d.ellipse((126,y,133,y+7),fill=c)
    elif key=='carl_bot':
        d.rounded_rectangle((69,92,187,179),radius=24,outline=c,width=14)
        d.ellipse((93,122,113,142),fill=c)
        d.ellipse((143,122,163,142),fill=c)
        line((107,158,149,158),10)
        line((128,74,128,92),12)
        d.ellipse((119,60,137,78),fill=c)
    path=os.path.join(OUT,f'{key}.png')
    im.resize((64,64),Image.Resampling.LANCZOS).save(path,optimize=True)
    im.save(os.path.join(OUT,f'{key}-master-256.png'),optimize=True)
    return im

masters=[make(*r) for r in ROLES]
sheet=Image.new('RGB',(1000,720),(18,21,28))
d=ImageDraw.Draw(sheet)
font=ImageFont.truetype(r'C:\Windows\Fonts\arial.ttf',23)
for i,((name,key,_),im) in enumerate(zip(ROLES,masters)):
    x=30+(i%4)*245;y=20+(i//4)*230
    tile=im.resize((150,150),Image.Resampling.LANCZOS)
    sheet.paste(tile,(x+36,y),tile)
    d.text((x+8,y+164),name,font=font,fill=(234,238,245))
sheet.save(os.path.join(OUT,'role-icons-preview.jpg'),quality=92)
with open(os.path.join(OUT,'README.txt'),'w',encoding='utf-8') as f:
    f.write('LACED ROLE ICONS\n\nUpload the 64x64 PNG files. Files ending -master-256.png are editable higher-resolution copies, not for upload. All 12 roles from the supplied screenshots are included. These are original drawings inspired by the reference folder, not copies of its icon files. No server changes were made.\n')
with zipfile.ZipFile(os.path.join(ROOT,'Laced-Discord-Role-Icons.zip'),'w',zipfile.ZIP_DEFLATED) as z:
    for name in os.listdir(OUT):
        z.write(os.path.join(OUT,name),arcname=name)
print(OUT)
