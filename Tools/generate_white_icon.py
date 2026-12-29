"""Generates a pure white squircle icon with black checklist glyph."""
import math
import os
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..", "Resources")
S = 1024

def squircle_mask(size, radius_ratio=0.22):
    """Creates a squircle mask using rounded rectangle with high corner radius."""
    mask = Image.new("L", (size, size), 0)
    draw = ImageDraw.Draw(mask)

    # Squircle as a rounded rectangle with very high corner radius
    r = int(size * radius_ratio)
    draw.rounded_rectangle([0, 0, size - 1, size - 1], radius=r, fill=255)

    return mask

def draw_checklist_glyph(draw, cx, cy, base_size):
    """Draws a checklist glyph centered at cx, cy."""
    scale = base_size / 1024.0

    # Outer rounded square
    padding = int(20 * scale)
    size = int(280 * scale)
    x = int(cx - size // 2)
    y = int(cy - size // 2)
    radius = int(40 * scale)
    width = int(12 * scale)

    draw.rounded_rectangle([x, y, x + size, y + size], radius=radius, outline=(0, 0, 0), width=width)

    # First checkmark
    check_y1 = int(cy - 70 * scale)
    draw_checkmark(draw, int(cx - 60 * scale), check_y1, scale)

    # Second checkmark
    check_y2 = int(cy + 70 * scale)
    draw_checkmark(draw, int(cx - 60 * scale), check_y2, scale)

def draw_checkmark(draw, x, y, scale):
    """Draws a checkmark at position."""
    size = int(32 * scale)
    # Circle
    draw.ellipse([x - size, y - size, x + size, y + size], fill=(0, 0, 0))

    # Checkmark inside
    tick_size = int(20 * scale)
    offset = int(5 * scale)
    height = int(12 * scale)
    width = int(6 * scale)
    draw.line([x - tick_size, y, x - offset, y + height, x + tick_size, y - height],
              fill=(255, 255, 255), width=width)

def render(size=S):
    """Renders the icon at the specified size."""
    # Create white background
    img = Image.new("RGBA", (size, size), (255, 255, 255, 255))

    # Create squircle mask
    mask = squircle_mask(size, radius_ratio=0.22)

    # Apply mask to get squircle shape
    img.putalpha(mask)

    # Draw the checklist glyph
    draw = ImageDraw.Draw(img)
    draw_checklist_glyph(draw, size // 2, size // 2, size)

    return img

def main():
    out = os.path.join(ROOT, "AppIcon.iconset")
    os.makedirs(out, exist_ok=True)

    # Generate master icon
    master = render(S)
    master.save(os.path.join(ROOT, "AppIcon-1024.png"))

    # Generate each size independently for proper scaling
    sizes = {
        "icon_16x16.png": 16, "icon_16x16@2x.png": 32,
        "icon_32x32.png": 32, "icon_32x32@2x.png": 64,
        "icon_128x128.png": 128, "icon_128x128@2x.png": 256,
        "icon_256x256.png": 256, "icon_256x256@2x.png": 512,
        "icon_512x512.png": 512, "icon_512x512@2x.png": 1024,
    }

    for name, px in sizes.items():
        render(px).save(os.path.join(out, name))

    print("White squircle icon written to", out)

if __name__ == "__main__":
    main()
