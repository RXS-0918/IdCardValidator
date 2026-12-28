#!/usr/bin/env python3
"""生成启动图标（需要 Pillow）。在 CI 中由 pip 安装 pillow。"""
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
RES = ROOT / "app" / "src" / "main" / "res"
S = 1024
im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
bg = Image.new("RGBA", (S, S), (0, 0, 0, 0))
bd = ImageDraw.Draw(bg)
for y in range(S):
    t = y / (S - 1)
    r = int(59 + (29 - 59) * t)
    g = int(130 + (78 - 130) * t)
    b = int(246 + (216 - 246) * t)
    bd.line([(0, y), (S, y)], fill=(r, g, b, 255))
mask = Image.new("L", (S, S), 0)
ImageDraw.Draw(mask).rounded_rectangle([0, 0, S - 1, S - 1], radius=220, fill=255)
im = Image.composite(bg, im, mask)
d = ImageDraw.Draw(im)
shield = [(512, 128), (788, 232), (788, 470), (772, 565), (706, 676),
          (600, 776), (512, 832), (424, 776), (318, 676), (252, 565),
          (236, 470), (236, 232)]
d.polygon(shield, fill=(255, 255, 255, 245))
d.line([(370, 492), (468, 590), (664, 388)], fill=(37, 99, 235, 255), width=74, joint="curve")
for pt in [(370, 492), (468, 590), (664, 388)]:
    d.ellipse([pt[0] - 37, pt[1] - 37, pt[0] + 37, pt[1] + 37], fill=(37, 99, 235, 255))
for name, size in [("mdpi", 48), ("hdpi", 72), ("xhdpi", 96), ("xxhdpi", 144), ("xxxhdpi", 192)]:
    out = RES / ("mipmap-" + name)
    out.mkdir(parents=True, exist_ok=True)
    im.resize((size, size), Image.LANCZOS).save(out / "ic_launcher.png")
print("icons generated")
