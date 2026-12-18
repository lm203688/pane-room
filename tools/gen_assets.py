#!/usr/bin/env python3
"""Deterministic 1024 icon for Hidden Ones: The Pane Room."""
import math
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "assets")
FONT_BOLD = os.path.join(ASSETS, "fonts", "DejaVuSerif-Bold.ttf")
FONT_SERIF = os.path.join(ASSETS, "fonts", "DejaVuSerif.ttf")
os.makedirs(ASSETS, exist_ok=True)


def make_icon():
    S = 1024
    yy, xx = np.mgrid[0:S, 0:S]
    t = yy / float(S)
    arr = np.zeros((S, S, 3), dtype=np.float32)
    arr[:, :, 0] = 7 + 16 * t
    arr[:, :, 1] = 13 + 22 * t
    arr[:, :, 2] = 27 + 38 * t

    def glow(cx, cy, radius, color, strength):
        d = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2)
        a = np.clip(1.0 - d / radius, 0, 1) ** 2 * strength
        for i in range(3):
            arr[:, :, i] += (color[i] - arr[:, :, i]) * a

    glow(512, 390, 660, (40, 92, 156), 0.50)
    glow(210, 240, 430, (104, 70, 34), 0.32)
    glow(810, 690, 470, (100, 34, 54), 0.32)
    img = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGB").convert("RGBA")
    d = ImageDraw.Draw(img, "RGBA")

    # Distant roofs and rain.
    d.polygon([(0, 700), (170, 640), (320, 675), (500, 610), (690, 660), (860, 620), (1024, 660), (1024, 1024), (0, 1024)], fill=(8, 18, 32, 240))
    for i in range(80):
        rx = (i * 137) % 1024
        ry = (i * 211) % 640
        ln = 24 + (i % 4) * 9
        d.line([(rx, ry), (rx - ln * 0.25, ry + ln)], fill=(164, 196, 228, 34), width=2)

    # Light rays behind the window.
    cx, cy = 512, 372
    for k in range(24):
        ang = k * math.tau / 24.0
        x1, y1 = cx + math.cos(ang) * 210, cy + math.sin(ang) * 210
        x2, y2 = cx + math.cos(ang) * 540, cy + math.sin(ang) * 540
        d.line([(x1, y1), (x2, y2)], fill=(246, 200, 118, 19), width=7)

    # Halo.
    halo = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    hd = ImageDraw.Draw(halo, "RGBA")
    for rr, aa in [(360, 24), (280, 42), (200, 64)]:
        hd.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], fill=(80, 170, 238, aa))
    img.alpha_composite(halo.filter(ImageFilter.GaussianBlur(48)))
    d = ImageDraw.Draw(img, "RGBA")

    # Gothic lancet frame shadow.
    def arch_poly(cx, top, bottom, halfw, shoulder):
        pts = []
        pts.append((cx - halfw, bottom))
        pts.append((cx - halfw, shoulder))
        for k in range(13):
            a = math.pi + (math.pi * k / 12.0)
            # two tight arcs forming a pointed crown
            pts.append((cx + math.cos(a) * halfw * 0.72, shoulder - 24 + math.sin(a) * (shoulder - top)))
        pts.append((cx + halfw, shoulder))
        pts.append((cx + halfw, bottom))
        return pts

    shadow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow, "RGBA")
    sp = arch_poly(512, 108, 670, 286, 268)
    sd.polygon([(x + 6, y + 18) for x, y in sp], fill=(0, 0, 0, 170))
    img.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(26)))
    d = ImageDraw.Draw(img, "RGBA")

    # Stone arch frame with gold inner rim.
    d.polygon(sp, fill=(70, 52, 34, 255))
    d.line(sp + [sp[0]], fill=(196, 150, 86, 255), width=12)
    inner = arch_poly(512, 150, 636, 232, 286)
    d.polygon(inner, fill=(18, 24, 38, 255))
    d.line(inner + [inner[0]], fill=(228, 178, 104, 255), width=8)

    # 3x3 glass grid, slightly inset.
    gx0, gy0, gx1, gy1 = 306, 242, 718, 606
    cols = [(46, 112, 208), (228, 158, 56), (198, 62, 72), (36, 170, 154), (78, 148, 228), (234, 178, 72), (150, 66, 170), (52, 128, 196)]
    cell_w = (gx1 - gx0) / 3.0
    cell_h = (gy1 - gy0) / 3.0
    idx = 0
    for r in range(3):
        for c in range(3):
            x0 = gx0 + c * cell_w + 5
            y0 = gy0 + r * cell_h + 5
            x1 = gx0 + (c + 1) * cell_w - 5
            y1 = gy0 + (r + 1) * cell_h - 5
            if r == 2 and c == 2:
                # Empty socket waiting for the last pane.
                d.rounded_rectangle([x0, y0, x1, y1], radius=10, fill=(10, 16, 26, 255), outline=(246, 202, 122, 255), width=7)
                d.line([(x0 + 28, y0 + 28), (x1 - 28, y1 - 28)], fill=(92, 104, 122, 150), width=4)
                d.line([(x1 - 28, y0 + 28), (x0 + 28, y1 - 28)], fill=(92, 104, 122, 150), width=4)
                d.ellipse([(x0 + x1) / 2 - 12, (y0 + y1) / 2 - 12, (x0 + x1) / 2 + 12, (y0 + y1) / 2 + 12], fill=(250, 206, 126, 190))
                continue
            col = cols[idx % len(cols)]
            idx += 1
            # Glass glow.
            glow_layer = Image.new("RGBA", (S, S), (0, 0, 0, 0))
            gd = ImageDraw.Draw(glow_layer, "RGBA")
            gd.rounded_rectangle([x0, y0, x1, y1], radius=10, fill=(col[0], col[1], col[2], 130), outline=(250, 206, 126, 255), width=6)
            img.alpha_composite(glow_layer.filter(ImageFilter.GaussianBlur(10)))
            d = ImageDraw.Draw(img, "RGBA")
            d.rounded_rectangle([x0, y0, x1, y1], radius=10, fill=(col[0], col[1], col[2], 255), outline=(248, 202, 122, 255), width=6)
            # Inner rose fragment.
            mx, my = (x0 + x1) / 2, (y0 + y1) / 2
            d.ellipse([mx - 22, my - 22, mx + 22, my + 22], outline=(250, 222, 156, 220), width=5)
            d.line([(mx - 40, my), (mx + 40, my)], fill=(34, 42, 62, 150), width=4)
            d.line([(mx, my - 40), (mx, my + 40)], fill=(34, 42, 62, 150), width=4)
            d.polygon([(mx, my - 54), (mx + 14, my - 20), (mx, my - 4), (mx - 14, my - 20)], fill=(255, 230, 162, 110))
            # Pane numerals 1..8.
            num = idx
            font_num = ImageFont.truetype(FONT_BOLD, 54)
            txt = str(num)
            bb = d.textbbox((0, 0), txt, font=font_num)
            d.rounded_rectangle([mx - 30, my - 30, mx + 30, my + 30], radius=24, fill=(12, 18, 30, 225), outline=(252, 212, 132, 255), width=4)
            d.text((mx - (bb[2] - bb[0]) / 2 - bb[0], my - (bb[3] - bb[1]) / 2 - bb[1]), txt, font=font_num, fill=(255, 242, 206, 255))

    # Lead cames across the grid.
    for c in (1, 2):
        x = gx0 + c * cell_w
        d.line([(x, gy0), (x, gy1)], fill=(18, 24, 36, 235), width=12)
        d.line([(x - 3, gy0), (x - 3, gy1)], fill=(150, 120, 74, 120), width=3)
    for r in (1, 2):
        y = gy0 + r * cell_h
        d.line([(gx0, y), (gx1, y)], fill=(18, 24, 36, 235), width=12)
        d.line([(gx0, y - 3), (gx1, y - 3)], fill=(150, 120, 74, 120), width=3)

    # A loose pane glint at the right of the arch.
    for gx, gy, rr in [(838, 320, 22), (156, 520, 18), (874, 610, 16)]:
        d.line([(gx - rr, gy), (gx + rr, gy)], fill=(255, 226, 158, 230), width=6)
        d.line([(gx, gy - rr), (gx, gy + rr)], fill=(255, 226, 158, 230), width=6)
        d.ellipse([gx - 6, gy - 6, gx + 6, gy + 6], fill=(255, 246, 210, 255))

    # Wordmark.
    try:
        font_small = ImageFont.truetype(FONT_SERIF, 40)
        txt_small = "HIDDEN ONES"
        bb = d.textbbox((0, 0), txt_small, font=font_small)
        d.text((512 - (bb[2] - bb[0]) / 2, 704), txt_small, font=font_small, fill=(228, 198, 140, 235))
        font = ImageFont.truetype(FONT_BOLD, 72)
        txt = "THE PANE ROOM"
        bb2 = d.textbbox((0, 0), txt, font=font)
        d.text((512 - (bb2[2] - bb2[0]) / 2, 766), txt, font=font, fill=(252, 240, 208, 250))
        d.line([(168, 886), (856, 886)], fill=(198, 158, 92, 200), width=4)
        font_tiny = ImageFont.truetype(FONT_SERIF, 28)
        txt_tiny = "NINE PANES  ·  ONE WINDOW"
        bb3 = d.textbbox((0, 0), txt_tiny, font=font_tiny)
        d.text((512 - (bb3[2] - bb3[0]) / 2, 908), txt_tiny, font=font_tiny, fill=(146, 214, 226, 220))
    except Exception:
        pass

    # Vignette and finish.
    vig = Image.new("L", (S, S), 0)
    vd = ImageDraw.Draw(vig)
    vd.ellipse([-260, -260, S + 260, S + 260], fill=255)
    vig = vig.filter(ImageFilter.GaussianBlur(120))
    black = Image.new("RGBA", (S, S), (4, 10, 18, 255))
    img = Image.composite(img, black, vig)
    img = img.filter(ImageFilter.UnsharpMask(radius=2, percent=78, threshold=3))
    img.convert("RGB").save(os.path.join(ASSETS, "icon.png"))
    img.convert("RGB").resize((512, 512), Image.LANCZOS).save(os.path.join(ASSETS, "icon_512.png"))
    print("icon written")


if __name__ == "__main__":
    make_icon()
