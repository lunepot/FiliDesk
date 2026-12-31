#!/usr/bin/env python3
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_icon import full_bleed, macos, symbol, mono, INK
from PIL import Image, ImageDraw

ROOT = sys.argv[1]
def save(img, rel, size=None):
    p = os.path.join(ROOT, rel)
    if size: img = img.resize((size, size), Image.LANCZOS)
    img.save(p); print("icon", rel, img.size)

FB, MAC = full_bleed(), macos()
# iOS set: keep each file's existing pixel size, full-bleed (system masks corners)
ios = os.path.join(ROOT, "flutter/ios/Runner/Assets.xcassets/AppIcon.appiconset")
for fn in os.listdir(ios):
    if fn.endswith(".png"):
        with Image.open(os.path.join(ios, fn)) as im: s = im.size[0]
        save(FB, f"flutter/ios/Runner/Assets.xcassets/AppIcon.appiconset/{fn}", s)
# Android
for dpi in ("mdpi","hdpi","xhdpi","xxhdpi","xxxhdpi"):
    base = f"flutter/android/app/src/main/res/mipmap-{dpi}"
    for fn in os.listdir(os.path.join(ROOT, base)):
        p = os.path.join(ROOT, base, fn)
        with Image.open(p) as im: s = im.size[0]
        if "foreground" in fn:      # adaptive foreground: mark inside safe zone
            save(symbol(1024, scale=0.62), f"{base}/{fn}", s)
        elif "round" in fn:
            im = FB.resize((s, s), Image.LANCZOS)
            mask = Image.new("L", (s*4, s*4), 0)
            ImageDraw.Draw(mask).ellipse([0, 0, s*4-1, s*4-1], fill=255)
            im.putalpha(mask.resize((s, s), Image.LANCZOS)); save(im, f"{base}/{fn}")
        elif "stat" in fn:          # notification: white silhouette
            save(mono(1024, ink=(255,255,255)), f"{base}/{fn}", s)
        else:
            save(FB, f"{base}/{fn}", s)
# adaptive background colour = paper
bg = os.path.join(ROOT, "flutter/android/app/src/main/res/values/ic_launcher_background.xml")
open(bg, "w").write('<?xml version="1.0" encoding="utf-8"?>\n<resources>\n    <color name="ic_launcher_background">#0047C7</color>\n</resources>\n')
# res/ + store
for rel, img in [("res/icon.png", FB), ("res/mac-icon.png", MAC),
                 ("res/128x128.png", FB), ("res/128x128@2x.png", FB),
                 ("res/64x64.png", FB), ("res/32x32.png", FB),
                 ("fastlane/metadata/android/en-US/images/icon.png", FB)]:
    p = os.path.join(ROOT, rel)
    with Image.open(p) as im: s = im.size[0]
    save(img, rel, s)
save(mono(1024, ink=(0,0,0)), "res/mac-tray-dark-x2.png", 60)
save(mono(1024, ink=(255,255,255)), "res/mac-tray-light-x2.png", 48)
# Windows .ico (rounded tile, transparent corners) + tray .ico (mono)
tile = MAC.crop((60, 60, 964, 964)).resize((256, 256), Image.LANCZOS)
for rel in ("res/icon.ico", "flutter/windows/runner/resources/app_icon.ico"):
    tile.save(os.path.join(ROOT, rel), sizes=[(16,16),(24,24),(32,32),(48,48),(64,64),(128,128),(256,256)])
    print("icon", rel)
mono(256, ink=INK).save(os.path.join(ROOT, "res/tray-icon.ico"),
                        sizes=[(16,16),(24,24),(32,32),(48,48)])
print("icon res/tray-icon.ico")
# macOS .icns
MAC.save(os.path.join(ROOT, "flutter/macos/Runner/AppIcon.icns"))
print("icon flutter/macos/Runner/AppIcon.icns")

SVG = '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <!-- FiliDesk mark: two cables ("fili") leaving a spine; the top one ends
       in a node, the remote machine. Frosted glass over deep system blue. -->
  <defs>
    <linearGradient id="field" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#2E8CFF"/>
      <stop offset="1" stop-color="#0038B8"/>
    </linearGradient>
    <linearGradient id="glass" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#FFFFFF"/>
      <stop offset="1" stop-color="#D6E8FF"/>
    </linearGradient>
  </defs>
  <rect width="1024" height="1024" fill="url(#field)"/>
  <g fill="url(#glass)">
    <rect x="296" y="248" width="124" height="528" rx="62"/>
    <rect x="296" y="248" width="340" height="124" rx="62"/>
    <rect x="296" y="450" width="260" height="124" rx="62"/>
    <circle cx="632" cy="512" r="46"/>
    <circle cx="736" cy="310" r="62"/>
  </g>
</svg>
'''
for rel in ("res/logo.svg", "flutter/assets/icon.svg"):
    open(os.path.join(ROOT, rel), "w").write(SVG); print("icon", rel)
HEADER = '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 640 160">
  <g transform="translate(16 16) scale(0.125)">
    <rect width="1024" height="1024" rx="228" fill="#0047C7"/>
    <g fill="#FFFFFF">
      <rect x="296" y="248" width="124" height="528" rx="62"/>
      <rect x="296" y="248" width="340" height="124" rx="62"/>
      <rect x="296" y="450" width="260" height="124" rx="62"/>
      <circle cx="632" cy="512" r="46"/>
      <circle cx="736" cy="310" r="62"/>
    </g>
  </g>
  <text x="168" y="102" font-family="-apple-system, 'SF Pro Display', 'Segoe UI', sans-serif"
        font-size="64" font-weight="600" letter-spacing="-1.5" fill="#1D1D1F">FiliDesk</text>
</svg>
'''
for rel in ("res/logo-header.svg", "res/filidesk-banner.svg"):
    p = os.path.join(ROOT, rel)
    if os.path.exists(p): open(p, "w").write(HEADER); print("icon", rel)
