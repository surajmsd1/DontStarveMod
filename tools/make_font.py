#!/usr/bin/env python3
"""Turns a .ttf into a font the game can load, with the black outline speech needs over the world.

    python3 tools/make_font.py Kalam-Bold.ttf fonts/kalam.zip

Needs Pillow and numpy. The game wants a zip with font.fnt (BMFont, as XML) and font.tex (DXT5, stored upside down);
see docs/dst-api/fonts.md. The outline is part of the picture, the game tints only the white.
"""
import io, struct, sys, zipfile
import numpy as np
from PIL import Image, ImageDraw, ImageFont

LINE, EM, BASE = 60, 50, 43     # line height, letter size and baseline in pixels
OUTLINE, PAD, SIDE = 3, 4, 1024
CHARS = [chr(c) for c in range(32, 127)] + list("\u00a1\u00bf\u00c0\u00c1\u00c4\u00c7\u00c8\u00c9\u00cd\u00d1\u00d3\u00d6\u00da\u00dc\u00df\u00e0\u00e1\u00e2\u00e4\u00e7\u00e8\u00e9\u00ea\u00eb\u00ed\u00ee\u00ef\u00f1\u00f3\u00f4\u00f6\u00fa\u00fb\u00fc\u2013\u2014\u2018\u2019\u201c\u201d\u2026")


def dxt5(img):
    px = np.asarray(img).astype(np.int32)
    h, w, _ = px.shape
    b = px.reshape(h // 4, 4, w // 4, 4, 4).transpose(0, 2, 1, 3, 4).reshape(-1, 16, 4)
    out = np.zeros(len(b), dtype=[("a0", "u1"), ("a1", "u1"), ("ai", "u1", 6), ("c0", "<u2"), ("c1", "<u2"), ("ci", "<u4")])
    a, grey = b[:, :, 3], b[:, :, 0]
    hi, lo = a.max(1), a.min(1)
    flat = hi == lo
    step = np.where(flat, 1, hi - lo)
    pos = np.rint((a - lo[:, None]) * 7 / step[:, None]).astype(np.int64)       # 0 = lowest .. 7 = highest
    code = np.where(pos == 7, 0, np.where(pos == 0, 1, 8 - pos))
    code[flat] = 0
    bits = (code << (3 * np.arange(16))).sum(1)
    out["a0"], out["a1"] = hi, lo
    out["ai"] = ((bits[:, None] >> (8 * np.arange(6))) & 255).astype("u1")
    # everything is a shade of grey between black and white
    out["c0"], out["c1"] = 0xFFFF, 0x0000
    shade = np.rint(grey * 3 / 255).astype(np.int64)                             # 0 black, 1, 2, 3 white
    out["ci"] = (np.array([1, 3, 2, 0])[shade] << (2 * np.arange(16))).sum(1).astype("<u4")
    return out.tobytes()


def main(ttf, target):
    font = ImageFont.truetype(ttf, EM)
    sheet, x, y, rows = Image.new("RGBA", (SIDE, SIDE)), 1, 1, []
    height = LINE + 2 * PAD
    for ch in CHARS:
        advance = font.getlength(ch)
        left, top, right, bottom = font.getbbox(ch, anchor="ls")
        w, h = right - left + 2 * PAD, bottom - top + 2 * PAD
        if x + w + 2 > SIDE:
            x, y = 1, y + height + 6
        mask, edge = Image.new("L", (w, h)), Image.new("L", (w, h))
        ImageDraw.Draw(mask).text((PAD - left, PAD - top), ch, font=font, fill=255, anchor="ls")
        ImageDraw.Draw(edge).text((PAD - left, PAD - top), ch, font=font, fill=255, anchor="ls", stroke_width=OUTLINE, stroke_fill=255)
        glyph = Image.merge("RGBA", (mask, mask, mask, Image.fromarray(np.maximum(np.asarray(mask), np.asarray(edge)))))
        sheet.paste(glyph, (x, y))
        rows.append(f'    <char id="{ord(ch)}" x="{x}" y="{y}" width="{w}" height="{h}" xoffset="{left - PAD}" yoffset="{BASE + top - PAD}" xadvance="{round(advance)}" page="0" chnl="15" />')
        x += w + 2
    tall = 4 * ((y + height + 3) // 4)
    tall = next(p for p in (64, 128, 256, 512, 1024) if p >= tall)
    sheet = sheet.crop((0, 0, SIDE, tall))
    data = dxt5(sheet.transpose(Image.FLIP_TOP_BOTTOM))
    tex = b"KTEX" + struct.pack("<IHHHI", 0xFFF02220, SIDE, tall, 0, len(data)) + data
    fnt = f'''<?xml version="1.0"?>
<font>
  <info face="{font.getname()[0]}" size="{LINE}" bold="0" italic="0" charset="" unicode="1" stretchH="100" smooth="1" aa="1" padding="3,3,3,3" spacing="2,2" outline="0"/>
  <common lineHeight="{LINE}" base="{BASE}" scaleW="{SIDE}" scaleH="{tall}" pages="1" packed="0" alphaChnl="1" redChnl="0" greenChnl="0" blueChnl="0"/>
  <pages>
    <page id="0" file="font_0.png" />
  </pages>
  <chars count="{len(rows)}">
''' + "\n".join(rows) + "\n  </chars>\n</font>\n"
    with zipfile.ZipFile(target, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("font.fnt", fnt)
        z.writestr("font.tex", tex)
    print(target, f"{SIDE}x{tall}, {len(rows)} letters")


if __name__ == "__main__":
    main(*sys.argv[1:3])
