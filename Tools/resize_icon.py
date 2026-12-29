"""Resizes AppIcon-1024.png to all required icon sizes for the iconset."""
import os
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..", "Resources")

def main():
    source = os.path.join(ROOT, "AppIcon-1024.png")
    out = os.path.join(ROOT, "AppIcon.iconset")

    if not os.path.exists(source):
        print(f"Error: {source} not found!")
        return

    os.makedirs(out, exist_ok=True)
    master = Image.open(source)

    sizes = {
        "icon_16x16.png": 16, "icon_16x16@2x.png": 32,
        "icon_32x32.png": 32, "icon_32x32@2x.png": 64,
        "icon_128x128.png": 128, "icon_128x128@2x.png": 256,
        "icon_256x256.png": 256, "icon_256x256@2x.png": 512,
        "icon_512x512.png": 512, "icon_512x512@2x.png": 1024,
    }

    for name, px in sizes.items():
        master.resize((px, px), Image.LANCZOS).save(os.path.join(out, name))

    print("Icon resized and written to", out)

if __name__ == "__main__":
    main()
