from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter


OUT = Path(__file__).resolve().parent
JUPITER = Path(r"C:\Users\Lacedyaza\AppData\Local\Real\workspace\MKS\mks-panel-planet.png")
LETTER = Path(r"C:\Users\Lacedyaza\.codex\generated_images\01a1dc30-ed75-7000-a79f-26871e9c4bbc\exec-91ca4f48-75ab-4908-9daa-47458d7c6a93.png")


def crop_alpha(im: Image.Image) -> Image.Image:
    im = im.convert("RGBA")
    return im.crop(im.getchannel("A").getbbox())


def fit(im: Image.Image, max_size: tuple[int, int]) -> Image.Image:
    im = im.copy()
    im.thumbnail(max_size, Image.Resampling.LANCZOS)
    return im


def place(dst: Image.Image, src: Image.Image, cx: int, cy: int):
    dst.alpha_composite(src, (int(cx - src.width / 2), int(cy - src.height / 2)))


planet = crop_alpha(Image.open(JUPITER))
letter = crop_alpha(Image.open(LETTER))
assert abs(planet.width - planet.height) / max(planet.size) < 0.20, "Original planet crop must remain near square"

base = Image.new("RGBA", (1024, 1024), (0, 0, 0, 255))
# Both assets are scaled UNIFORMLY. The original round planet is never resized
# to a forced rectangular width/height.
place(base, fit(planet, (730, 730)), 512, 526)
place(base, fit(letter, (570, 605)), 510, 518)
base.convert("RGB").save(OUT / "laced-icon-1024.png", quality=100)
base.resize((512, 512), Image.Resampling.LANCZOS).convert("RGB").save(OUT / "laced-icon-512.png")

transparent = Image.new("RGBA", base.size)
place(transparent, fit(planet, (730, 730)), 512, 526)
place(transparent, fit(letter, (570, 605)), 510, 518)
transparent.save(OUT / "laced-mark-transparent.png")


small = base.resize((512, 512), Image.Resampling.LANCZOS).convert("RGB")
letter_only = Image.new("RGBA", (1024, 1024))
place(letter_only, fit(letter, (570, 605)), 510, 518)
metal_mask = letter_only.getchannel("A").resize((512, 512), Image.Resampling.LANCZOS)


def ease(u: float) -> float:
    return u * u * (3 - 2 * u)


def sweep(frame: int) -> Image.Image:
    # A single specular highlight moves over metal in two continuous stages:
    # down the slanted L stem, then across its horizontal foot. The highlight
    # is multiplied by the ACTUAL L alpha, so it cannot float over Jupiter.
    t = frame / 48
    light = Image.new("L", (512, 512))
    d = ImageDraw.Draw(light)
    if 0.12 <= t < 0.55:
        u = ease((t - 0.12) / 0.43)
        x = 262 - 107 * u
        y = 166 + 171 * u
        d.line((x - 43, y - 26, x + 43, y + 26), fill=205, width=15)
        d.ellipse((x - 8, y - 8, x + 8, y + 8), fill=220)
    elif 0.55 <= t < 0.90:
        u = ease((t - 0.55) / 0.35)
        x = 160 + 195 * u
        y = 330 - 4 * u
        d.line((x - 12, y - 30, x + 12, y + 30), fill=190, width=14)
        d.ellipse((x - 7, y - 7, x + 7, y + 7), fill=205)
    light = light.filter(ImageFilter.GaussianBlur(9))
    light = ImageChops.multiply(light, metal_mask)
    sheen = Image.merge("RGB", (light, light, light))
    return ImageChops.screen(small, sheen)


frames = [sweep(i) for i in range(48)]
# Shared grayscale palette across all frames prevents frame-to-frame color jitter.
palette_image = Image.new("P", (16, 16))
palette_image.putpalette([v for i in range(256) for v in (i, i, i)])
pal = [f.convert("L").convert("RGB").quantize(palette=palette_image) for f in frames]
pal[0].save(OUT / "laced-icon-glint.gif", save_all=True, append_images=pal[1:], duration=75, loop=0, optimize=True, disposal=2)
frames[0].save(OUT / "laced-icon-glint.webp", save_all=True, append_images=frames[1:], duration=75, loop=0, quality=88, method=6)


def energy_frame(i: int) -> Image.Image:
    t = i / 48
    phase = 2 * math.pi * t
    canvas = Image.new("RGBA", (512, 512), (0, 0, 0, 255))

    # The planet and its ring rock as ONE rigid layer. Both keep the original
    # aspect ratio; the L stays steady so it is readable at Discord size.
    p = Image.new("RGBA", (512, 512))
    place(p, fit(planet, (365, 365)), 256, round(263 + 3 * math.sin(phase)))
    p = p.rotate(5.0 * math.sin(phase), resample=Image.Resampling.BICUBIC)
    glow_alpha = p.getchannel("A").filter(ImageFilter.GaussianBlur(24))
    glow_alpha = glow_alpha.point(lambda v: int(v * (0.15 + 0.11 * (1 + math.sin(phase - 0.6)) / 2)))
    halo = Image.new("RGBA", p.size, (192, 204, 225, 0))
    halo.putalpha(glow_alpha)
    canvas = Image.alpha_composite(canvas, halo)
    canvas = Image.alpha_composite(canvas, p)

    l = Image.new("RGBA", (512, 512))
    pulse = 1 + 0.025 * math.sin(phase - 0.9)
    place(l, fit(letter, (round(285 * pulse), round(302 * pulse))), 255, 259)
    canvas = Image.alpha_composite(canvas, l)

    # Brighter diagonal reflection runs on the actual metal only. It resolves
    # into the lower foot; no free-floating star or crosshair can appear.
    spec = Image.new("L", (512, 512))
    sd = ImageDraw.Draw(spec)
    if 0.10 <= t <= 0.72:
        u = ease((t - 0.10) / 0.62)
        if u < 0.52:
            v = ease(u / 0.52)
            x, y = 262 - 106 * v, 166 + 170 * v
            sd.line((x - 43, y - 26, x + 43, y + 26), fill=245, width=21)
        else:
            v = ease((u - 0.52) / 0.48)
            x, y = 156 + 205 * v, 333 - 6 * v
            sd.line((x - 14, y - 34, x + 14, y + 34), fill=235, width=18)
    spec = spec.filter(ImageFilter.GaussianBlur(9))
    spec = ImageChops.multiply(spec, l.getchannel("A"))
    sheen = Image.merge("RGB", (spec, spec, spec))
    result = ImageChops.screen(canvas.convert("RGB"), sheen)

    # Sparse distant stars breathe softly in negative space, independent of
    # the logo. Their 1px cores never obscure the planet or the letter.
    star = Image.new("RGBA", (512, 512))
    st = ImageDraw.Draw(star)
    for n, (x, y) in enumerate(((81, 110), (432, 101), (438, 385), (88, 411))):
        a = int(25 + 58 * max(0, math.sin(phase + n * 1.7)))
        st.ellipse((x-1, y-1, x+1, y+1), fill=(238, 244, 255, a))
    result = Image.alpha_composite(result.convert("RGBA"), star)
    return result.convert("RGB")


energy = [energy_frame(i) for i in range(48)]
energy_pal = [f.convert("L").convert("RGB").quantize(palette=palette_image) for f in energy]
energy_pal[0].save(OUT / "laced-icon-energy.gif", save_all=True, append_images=energy_pal[1:], duration=75, loop=0, optimize=True, disposal=2)
energy[0].save(OUT / "laced-icon-energy.webp", save_all=True, append_images=energy[1:], duration=75, loop=0, quality=88, method=6)
print("Built Laced icon assets from original round Jupiter and separate chrome L")
