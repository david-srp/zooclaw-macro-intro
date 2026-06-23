#!/usr/bin/env python3
"""Assemble the 23 captured slide PNGs (/tmp/slides/s_00..22.png) into one PDF."""
import glob, os
from PIL import Image

files = sorted(glob.glob("/tmp/slides/s_*.png"))
assert len(files) == 23, f"expected 23 slides, found {len(files)}: {files}"

# 3200x2000 px @ 240 dpi -> 13.33in x 8.33in (16:10 landscape)
DPI = 240
imgs = []
for f in files:
    im = Image.open(f).convert("RGB")
    imgs.append(im)

out = "/Users/davidlu/Documents/Githubcoding/企业agent宏观deck/AGI已经到来-中欧企业Agent宏观.pdf"
imgs[0].save(out, "PDF", resolution=DPI, save_all=True, append_images=imgs[1:])
print("wrote", out)
print("pages:", len(imgs), "| %.2f MB" % (os.path.getsize(out) / 1024 / 1024))
