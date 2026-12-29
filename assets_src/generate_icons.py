"""
Generates small, original, flat-style product icons for the AgriStock demo.
No stock photography, no trademarked artwork — just simple geometric shapes
drawn with Pillow, at 4x supersample then downscaled for clean anti-aliasing.

Output: 512x512 PNGs, copied from here into both the Angular admin's
public/images/products/ and the Flutter app's assets/images/products/.
"""
import os
from PIL import Image, ImageDraw

SCALE = 4
SIZE = 512
BIG = SIZE * SCALE

OUT_DIR = os.path.join(os.path.dirname(__file__), "out")
os.makedirs(OUT_DIR, exist_ok=True)


def new_canvas(bg):
    img = Image.new("RGBA", (BIG, BIG), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    pad = int(BIG * 0.06)
    draw.rounded_rectangle([pad, pad, BIG - pad, BIG - pad], radius=int(BIG * 0.16), fill=bg)
    return img, draw


def egg(draw, cx, cy, w, h, fill, outline=None, shine=True, e=0.22, n=72):
    # A proper single egg silhouette via a parametric "egg curve": narrower,
    # pointier top and a fuller, rounder bottom — not two overlapping circles.
    import math
    pts = []
    for i in range(n):
        t = 2 * math.pi * i / n
        ux, uy = math.sin(t), -math.cos(t)
        r = 1 - e * math.cos(t)
        pts.append((cx + ux * r * (w / 2), cy + uy * r * (h / 2)))
    draw.polygon(pts, fill=fill, outline=outline)
    if outline:
        draw.line(pts + [pts[0]], fill=outline, width=max(1, int(BIG * 0.004)))
    if shine:
        sw, sh = w * 0.2, h * 0.13
        draw.ellipse([cx - w * 0.2, cy - h * 0.26, cx - w * 0.2 + sw, cy - h * 0.26 + sh], fill=(255, 255, 255, 150))


def save(img, name):
    img = img.resize((SIZE, SIZE), Image.LANCZOS)
    img.save(os.path.join(OUT_DIR, name))
    print("wrote", name)


def make_tray():
    img, draw = new_canvas((255, 245, 214, 255))  # pale yellow
    cols, rows = 3, 2
    margin = BIG * 0.2
    gx = (BIG - 2 * margin) / cols
    gy = (BIG * 0.56) / rows
    top = BIG * 0.22
    for r in range(rows):
        for c in range(cols):
            cx = margin + gx * c + gx / 2
            cy = top + gy * r + gy / 2
            egg(draw, cx, cy, gx * 0.72, gy * 0.82, (250, 236, 198, 255), outline=(214, 180, 120, 255))
    save(img, "egg-tray.png")


def make_crate():
    img, draw = new_canvas((214, 168, 110, 255))  # warm wood tan
    # crate slats
    for i in range(1, 4):
        y = BIG * (0.18 + i * 0.16)
        draw.line([BIG * 0.08, y, BIG * 0.92, y], fill=(178, 132, 78, 255), width=int(BIG * 0.012))
    cols, rows = 3, 3
    margin = BIG * 0.17
    top = BIG * 0.16
    gx = (BIG - 2 * margin) / cols
    gy = (BIG * 0.66) / rows
    for r in range(rows):
        for c in range(cols):
            cx = margin + gx * c + gx / 2
            cy = top + gy * r + gy / 2
            egg(draw, cx, cy, gx * 0.62, gy * 0.72, (255, 248, 225, 255), outline=(178, 132, 78, 255), shine=False)
    save(img, "egg-crate.png")


def make_liquid():
    img, draw = new_canvas((205, 232, 219, 255))  # soft teal
    # pouch/carton shape with a spout
    body = [BIG * 0.3, BIG * 0.28, BIG * 0.7, BIG * 0.82]
    draw.rounded_rectangle(body, radius=int(BIG * 0.08), fill=(255, 255, 255, 255), outline=(120, 170, 150, 255), width=int(BIG * 0.01))
    draw.polygon([
        (BIG * 0.42, BIG * 0.28), (BIG * 0.58, BIG * 0.28), (BIG * 0.5, BIG * 0.16)
    ], fill=(255, 255, 255, 255), outline=(120, 170, 150, 255))
    # a simple yolk-colored droplet to signal "liquid egg"
    cx, cy = BIG * 0.5, BIG * 0.56
    r = BIG * 0.11
    draw.ellipse([cx - r, cy - r * 0.2, cx + r, cy + r * 1.6], fill=(247, 181, 56, 255))
    draw.polygon([(cx - r, cy - r * 0.2 + r * 0.7), (cx + r, cy - r * 0.2 + r * 0.7), (cx, cy - r * 1.1)], fill=(247, 181, 56, 255))
    save(img, "egg-liquid.png")


def make_powder():
    img, draw = new_canvas((238, 221, 195, 255))  # warm tan
    # a simple stand-up pouch
    pts = [
        (BIG * 0.3, BIG * 0.28), (BIG * 0.7, BIG * 0.28),
        (BIG * 0.74, BIG * 0.82), (BIG * 0.26, BIG * 0.82),
    ]
    draw.polygon(pts, fill=(255, 255, 255, 255), outline=(176, 150, 110, 255))
    draw.rectangle([BIG * 0.42, BIG * 0.2, BIG * 0.58, BIG * 0.3], fill=(255, 255, 255, 255), outline=(176, 150, 110, 255))
    # sprinkle dots for "powder"
    import random
    random.seed(7)
    for _ in range(26):
        x = random.uniform(BIG * 0.33, BIG * 0.67)
        y = random.uniform(BIG * 0.4, BIG * 0.72)
        r = BIG * 0.012
        draw.ellipse([x - r, y - r, x + r, y + r], fill=(244, 200, 110, 255))
    save(img, "egg-powder.png")


def make_generic():
    img, draw = new_canvas((31, 61, 31, 255))  # brand green
    egg(draw, BIG * 0.5, BIG * 0.52, BIG * 0.46, BIG * 0.56, (255, 248, 225, 255))
    save(img, "egg-generic.png")


make_tray()
make_crate()
make_liquid()
make_powder()
make_generic()
