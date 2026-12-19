"""Kesit ikonunu uretir: ikiye kesilmis bir sayfa. Kaynak burada, PNG'ler bundan turetilir.

Calistirma: python3 tool/make_icon.py
"""
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
NAVY = (46, 94, 140, 255)
PAPER = (250, 250, 247, 255)
LINE = (46, 94, 140, 110)
S = 4096  # supersampling


def page_polygon(dx, dy):
    # Sayfa: sag ust kosesi kivrik dikdortgen
    l, t, r, b, fold = 1180, 760, 2916, 3336, 520
    return [(l + dx, t + dy), (r - fold + dx, t + dy), (r + dx, t + fold + dy), (r + dx, b + dy), (l + dx, b + dy)]


def draw(size, background=True):
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if background:
        d.rounded_rectangle([0, 0, S - 1, S - 1], radius=900, fill=NAVY)
    # Kesik cizgisi: sol alttan sag uste capraz. Iki parca cizgiye dik yonde ayrilir.
    cut_a, cut_b = (900, 2700), (3200, 1500)
    gap = 110
    for sign in (-1, 1):
        part = Image.new("L", (S, S), 0)
        pd = ImageDraw.Draw(part)
        if sign < 0:
            pd.polygon([(0, 0), (S, 0), (S, cut_b[1] - (cut_b[0] - S) * 0), cut_b, cut_a, (0, cut_a[1])], fill=255)
        else:
            pd.polygon([(0, cut_a[1]), cut_a, cut_b, (S, cut_b[1]), (S, S), (0, S)], fill=255)
        dx, dy = (-sign * gap * 0.46, sign * gap)
        layer = Image.new("RGBA", (S, S), (0, 0, 0, 0))
        ld = ImageDraw.Draw(layer)
        ld.polygon(page_polygon(dx, dy), fill=PAPER)
        # Metin satirlari
        for k in range(6):
            y = 1500 + k * 300 + dy
            ld.rounded_rectangle([1460 + dx, y, 2620 - (k % 3) * 220 + dx, y + 90], radius=45, fill=LINE)
        shifted_mask = part.transform(part.size, Image.AFFINE, (1, 0, -dx, 0, 1, -dy))
        img.paste(layer, (0, 0), Image.composite(layer, Image.new("RGBA", (S, S)), shifted_mask).split()[3])
    return img.resize((size, size), Image.LANCZOS)


def main():
    full = draw(1024)
    full.save(ROOT / "tool" / "icon-1024.png")
    for density, px in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        draw(px).save(ROOT / f"android/app/src/main/res/mipmap-{density}/ic_launcher.png")
    mac = ROOT / "macos/Runner/Assets.xcassets/AppIcon.appiconset"
    for px in (16, 32, 64, 128, 256, 512, 1024):
        # macOS ikonlari kenarda bosluk birakir
        canvas = Image.new("RGBA", (px, px), (0, 0, 0, 0))
        inner = round(px * 0.82)
        canvas.paste(draw(inner), ((px - inner) // 2, (px - inner) // 2))
        canvas.save(mac / f"app_icon_{px}.png")
    full.save(ROOT / "windows/runner/resources/app_icon.ico", sizes=[(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])
    draw(256).save(ROOT / "linux/runner/app_icon.png")


if __name__ == "__main__":
    main()
