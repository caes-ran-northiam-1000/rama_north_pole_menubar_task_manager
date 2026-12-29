"""Generates the app icon PNGs into Resources/AppIcon.iconset.
Run: python3 Tools/make_icon.py   (requires Pillow)
Then build.sh converts the iconset to AppIcon.icns with iconutil on macOS."""
import math, os
from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..", "Resources")
S = 1024

def gradient(size, top, bottom):
    img = Image.new("RGB", (size, size))
    d = ImageDraw.Draw(img)
    for y in range(size):
        t = y / (size - 1)
        c = tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
        d.line([(0, y), (size, y)], fill=c)
    return img

def star_points(cx, cy, R, r, n=5, rot=-90):
    pts = []
    for i in range(2 * n):
        rad = R if i % 2 == 0 else r
        a = math.radians(rot + i * 180 / n)
        pts.append((cx + rad * math.cos(a), cy + rad * math.sin(a)))
    return pts

def render():
    # Background squircle
    mask = Image.new("L", (S, S), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, S - 1, S - 1], radius=230, fill=255)
    bg = gradient(S, (12, 28, 70), (46, 112, 222)).convert("RGBA")
    bg.putalpha(mask)
    canvas = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    canvas.alpha_composite(bg)

    # Soft drop shadow for the card
    shadow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle([212, 290, 812, 890], radius=70, fill=(0, 0, 0, 110))
    shadow = shadow.filter(ImageFilter.GaussianBlur(24))
    canvas.alpha_composite(shadow)

    # White task card
    card = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(card).rounded_rectangle([212, 260, 812, 860], radius=70, fill=(255, 255, 255, 255))
    canvas.alpha_composite(card)

    d = ImageDraw.Draw(canvas)
    blue = (46, 112, 222, 255)
    bar = (206, 220, 244, 255)
    for cy in (400, 540, 680):
        cx = 320
        d.ellipse([cx - 40, cy - 40, cx + 40, cy + 40], fill=blue)
        d.line([(cx - 18, cy), (cx - 5, cy + 14), (cx + 19, cy - 14)], fill=(255, 255, 255, 255), width=12, joint="curve")
        d.rounded_rectangle([cx + 70, cy - 22, 740, cy + 22], radius=22, fill=bar)

    # Gold north star over the card's top-right corner
    d.polygon(star_points(780, 240, 120, 50), fill=(255, 196, 64, 255), outline=(255, 255, 255, 255))

    return canvas

def main():
    out = os.path.join(ROOT, "AppIcon.iconset")
    os.makedirs(out, exist_ok=True)
    master = render()
    master.save(os.path.join(ROOT, "AppIcon-1024.png"))
    sizes = {
        "icon_16x16.png": 16, "icon_16x16@2x.png": 32,
        "icon_32x32.png": 32, "icon_32x32@2x.png": 64,
        "icon_128x128.png": 128, "icon_128x128@2x.png": 256,
        "icon_256x256.png": 256, "icon_256x256@2x.png": 512,
        "icon_512x512.png": 512, "icon_512x512@2x.png": 1024,
    }
    for name, px in sizes.items():
        master.resize((px, px), Image.LANCZOS).save(os.path.join(out, name))
    print("Icon written to", out)

if __name__ == "__main__":
    main()
