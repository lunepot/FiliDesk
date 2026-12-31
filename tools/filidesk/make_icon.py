#!/usr/bin/env python3
"""Generate the FiliDesk app icon.

The mark is an F formed by two cables leaving a spine, each ending in a
node, drawn as frosted glass over a deep blue field.
Grid: 1024. Stroke 124. Spine x=296..420, y=248..776.
Top arm y=248..372 to x=636; node centre (736,310) r=62.
Mid arm y=450..574 to x=556, node centre (632,512) r=46.
"""
from PIL import Image, ImageChops, ImageDraw, ImageFilter

INK = (0, 71, 199)            # deep system blue, for mono/tray use
BLUE_TOP = (46, 140, 255)     # #2E8CFF
BLUE_BOT = (0, 56, 184)       # #0038B8
GLASS_TOP = (255, 255, 255)
GLASS_BOT = (214, 232, 255)

S = 4  # supersample

def _mark_mask(size, scale=1.0, dx=0, dy=0):
    """Alpha mask of the FiliDesk mark on a size x size canvas."""
    img = Image.new("L", (size * S, size * S), 0)
    d = ImageDraw.Draw(img)
    def T(x, y):
        return (512 + (x - 512) * scale + dx, 512 + (y - 512) * scale + dy)
    def box(x0, y0, x1, y1):
        a, b = T(x0, y0), T(x1, y1)
        return [a[0] * S, a[1] * S, b[0] * S, b[1] * S]
    r = 62 * scale * S
    d.rounded_rectangle(box(296, 248, 420, 776), radius=r, fill=255)   # spine
    d.rounded_rectangle(box(296, 248, 636, 372), radius=r, fill=255)   # top cable
    d.rounded_rectangle(box(296, 450, 556, 574), radius=r, fill=255)   # mid cable
    for cx, cy, rr in ((736, 310, 62), (632, 512, 46)):                # nodes
        cx, cy = T(cx, cy); rr *= scale
        d.ellipse([(cx - rr) * S, (cy - rr) * S, (cx + rr) * S, (cy + rr) * S], fill=255)
    return img.resize((size, size), Image.LANCZOS)

def _vgrad(size, top, bot):
    img = Image.new("RGB", (1, size))
    for y in range(size):
        t = y / max(size - 1, 1)
        img.putpixel((0, y), tuple(round(top[i] + (bot[i] - top[i]) * t) for i in range(3)))
    return img.resize((size, size))

def symbol(size=1024, ink=None, coral=None, scale=1.0, dx=0, dy=0):
    """Transparent layer with only the mark. Default: frosted glass.
    With `ink` set: flat silhouette in that colour (tray/notification)."""
    mask = _mark_mask(size, scale=scale, dx=dx, dy=dy)
    if ink is not None:
        img = Image.new("RGBA", (size, size), ink + (255,))
        img.putalpha(mask)
        return img
    glass = _vgrad(size, GLASS_TOP, GLASS_BOT).convert("RGBA")
    glass.putalpha(mask.point(lambda a: a * 242 // 255))
    edge = Image.new("L", (size, size), 0)
    edge.paste(mask, (0, -3))
    edge = ImageChops.subtract(edge, mask).point(lambda a: min(255, a * 2))
    hi = Image.new("RGBA", (size, size), (255, 255, 255, 255))
    hi.putalpha(edge)
    glass.alpha_composite(hi)
    return glass

def field(size=1024):
    """Deep blue field with a soft light source top-left."""
    img = _vgrad(size, BLUE_TOP, BLUE_BOT).convert("RGBA")
    glow = Image.new("L", (size, size), 0)
    ImageDraw.Draw(glow).ellipse(
        [-size * 0.45, -size * 0.65, size * 0.75, size * 0.45], fill=90)
    glow = glow.filter(ImageFilter.GaussianBlur(size // 6))
    light = Image.new("RGBA", (size, size), (150, 200, 255, 255))
    light.putalpha(glow)
    img.alpha_composite(light)
    vig = Image.new("L", (size, size), 0)
    ImageDraw.Draw(vig).ellipse(
        [-size * 0.3, size * 0.35, size * 1.3, size * 1.45], fill=70)
    vig = vig.filter(ImageFilter.GaussianBlur(size // 5))
    dark = Image.new("RGBA", (size, size), (0, 24, 90, 255))
    dark.putalpha(vig)
    img.alpha_composite(dark)
    return img

def full_bleed(size=1024):
    img = field(size)
    shadow = Image.new("RGBA", (size, size), (0, 20, 80, 255))
    shadow.putalpha(_mark_mask(size).point(lambda a: a * 110 // 255))
    shadow = shadow.filter(ImageFilter.GaussianBlur(max(6, size // 64)))
    img.alpha_composite(shadow, (0, max(4, size // 128)))
    img.alpha_composite(symbol(size))
    return img

def macos(size=1024):
    """Squircle tile inset on transparency, soft contact shadow (macOS grid)."""
    tile = full_bleed(824)
    mask = Image.new("L", (824 * S, 824 * S), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, 824 * S - 1, 824 * S - 1], radius=185 * S, fill=255)
    tile.putalpha(mask.resize((824, 824), Image.LANCZOS))
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    shadow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    sh = Image.new("RGBA", (824, 824), (0, 30, 90, 255))
    sh.putalpha(tile.split()[3].point(lambda a: a * 90 // 255))
    shadow.alpha_composite(sh, (100, 112))
    shadow = shadow.filter(ImageFilter.GaussianBlur(18))
    canvas.alpha_composite(shadow)
    canvas.alpha_composite(tile, (100, 100))
    return canvas

def mono(size=1024, ink=(0, 0, 0)):
    return symbol(size, ink=ink)

if __name__ == "__main__":
    import os
    out = os.path.dirname(os.path.abspath(__file__))
    full_bleed().save(f"{out}/filidesk-1024.png")
    macos().save(f"{out}/filidesk-macos-1024.png")
    symbol().save(f"{out}/filidesk-mark.png")
    sheet = Image.new("RGB", (1240, 760), (255, 255, 255))
    d = ImageDraw.Draw(sheet)
    d.rectangle([0, 380, 1240, 760], fill=(28, 28, 30))
    icon = full_bleed()
    for y in (40, 420):
        x = 40
        for s in (300, 180, 120, 80, 48, 32, 16):
            im = icon.resize((s, s), Image.LANCZOS)
            sheet.paste(im, (x, y + (300 - s) // 2))
            x += s + 36
    sheet.save(f"{out}/preview.png")
    print("ok")
