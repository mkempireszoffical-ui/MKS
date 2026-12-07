from __future__ import annotations

import math
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont


OUT = Path(__file__).resolve().parent
MARK = Image.open(OUT / "laced-mark-transparent.png").convert("RGBA")
ICON = Image.open(OUT / "laced-icon-1024.png").convert("RGBA")
ANIM = Image.open(OUT / "laced-icon-energy.gif")
FONT = Path(r"C:\Windows\Fonts\seguisb.ttf")


def contain(im: Image.Image, bounds: tuple[int, int]) -> Image.Image:
    im = im.copy()
    im.thumbnail(bounds, Image.Resampling.LANCZOS)
    return im


def center(dst: Image.Image, src: Image.Image, xy: tuple[int, int]):
    dst.alpha_composite(src, (round(xy[0] - src.width / 2), round(xy[1] - src.height / 2)))


def bg(size: tuple[int, int], seed: int, focus: float = 0.31) -> Image.Image:
    w, h = size
    im = Image.new("RGBA", size, (3, 4, 7, 255))
    glow = Image.new("RGBA", size)
    d = ImageDraw.Draw(glow)
    cx, cy = int(w * focus), int(h * 0.50)
    r = int(min(w * 0.42, h * 0.75))
    d.ellipse((cx-r,cy-r,cx+r,cy+r), fill=(150, 162, 180, 38))
    glow = glow.filter(ImageFilter.GaussianBlur(max(30, h // 7)))
    im = Image.alpha_composite(im, glow)
    rnd = random.Random(seed)
    draw = ImageDraw.Draw(im)
    for _ in range(round(w*h/11000)):
        x, y = rnd.randrange(w), rnd.randrange(h)
        a = rnd.randrange(22, 70)
        draw.point((x, y), fill=(225, 232, 244, a))
    return im


def banner(size: tuple[int, int], center_x: float, scale: float, seed: int) -> Image.Image:
    w, h = size
    im = bg(size, seed, center_x)
    edge = round(h * scale)
    center(im, contain(MARK, (edge, edge)), (round(w*center_x), h//2))
    return im


# Icon-only art keeps the monogram as the brand. No rejected full wordmark is
# baked into any marketing image. Platform labels/UI can render Laced separately.
banner((1920, 1080), 0.32, 0.83, 12).save(OUT / "laced-promo-1920x1080.png")
banner((960, 540), 0.50, 0.80, 13).save(OUT / "laced-discord-banner-960x540.png")
banner((2560, 1440), 0.50, 0.70, 14).save(OUT / "laced-youtube-banner-2560x1440.png")

# Source-specific UI sizes, all uniform downscales of the approved composite.
for side in (512, 256, 128, 64):
    contain(MARK, (side, side)).save(OUT / f"laced-ui-mark-{side}.png")

for tier in ("FREE", "PREMIUM"):
    badge = Image.new("RGBA", (720, 180))
    center(badge, contain(MARK, (170, 170)), (92, 90))
    draw = ImageDraw.Draw(badge)
    draw.text((192, 43), "LACED", font=ImageFont.truetype(str(FONT), 58), fill=(239, 241, 245, 255))
    draw.text((195, 113), tier, font=ImageFont.truetype(str(FONT), 28), fill=(160, 169, 185, 255))
    badge.save(OUT / f"laced-{tier.lower()}-badge.png")

watermark = Image.new("RGBA", (420, 100))
center(watermark, contain(MARK, (96, 96)), (51, 50))
ImageDraw.Draw(watermark).text((115, 27), "LACED", font=ImageFont.truetype(str(FONT), 48), fill=(226, 230, 236, 255))
watermark.save(OUT / "laced-watermark.png")

# Banner motion reuses the selected icon loop: the mark itself animates, with
# no decorative orbit shape or moving text. Sample every other icon frame to
# keep the promotional GIF a practical size.
frames = []
plain = bg((960, 540), 20, 0.50)
for i in range(0, ANIM.n_frames, 2):
    ANIM.seek(i)
    fr = plain.copy()
    logo = contain(ANIM.convert("RGBA"), (470, 470))
    center(fr, logo, (480, 270))
    frames.append(fr.convert("RGB"))
frames[0].save(OUT / "laced-discord-banner-animated.gif", save_all=True, append_images=frames[1:], duration=150, loop=0, optimize=True, disposal=2)

print("Built Laced brand pack")
