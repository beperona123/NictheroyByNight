"""Builds the README banner (1200x340) from the island key art and the recolored logo.

The key art already carries the logo at the bottom right. This script optionally paints it out,
crops a 1200x340 strip around the monster's face and places the (vector-sharp) logo on the right,
at eye level. It also writes palette.json with the colors the README badges use.

Usage (from the repository root):
    python docs/media/_build/make_banner.py                       # downloads the key art
    python docs/media/_build/make_banner.py --keyart art.jpeg --y0 56 --keep-original-logo --out v1.jpg
Needs only Pillow.
"""
import argparse
import io
import json
import os
import urllib.request

from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
MEDIA = os.path.dirname(HERE)
KEYART_URL = 'https://cdn-0001.qstv.on.epicgames.com/xklCRdkmxfTbRfnzQO/image/landscape_comp.jpeg'
W, H = 1200, 340
LOGO_BOX_SRC = (1190, 600, 1900, 920)   # where the original logo sits in the 1920x1080 key art
EYES_SRC_Y = 400                        # vertical middle between the monster's two eyes (source px)


def load_keyart(spec):
    if spec.startswith(('http://', 'https://')):
        with urllib.request.urlopen(spec, timeout=30) as r:
            return Image.open(io.BytesIO(r.read())).convert('RGB')
    return Image.open(spec).convert('RGB')


def erase_original_logo(img):
    """Fill the original logo area row by row with the color of the dark column to its right."""
    x0, y0, x1, y1 = LOGO_BOX_SRC
    px = img.load()
    fill = Image.new('RGB', img.size)
    fp = fill.load()
    for y in range(y0, y1):
        samples = [px[x, y] for x in range(1895, 1919)]
        c = tuple(sum(s[i] for s in samples) // len(samples) for i in range(3))
        for x in range(x0, x1):
            fp[x, y] = c
    mask = Image.new('L', img.size, 0)
    ImageDraw.Draw(mask).rectangle((x0 + 2, y0 + 2, x1 - 12, y1 - 6), fill=255)
    mask = mask.filter(ImageFilter.GaussianBlur(4))
    return Image.composite(fill, img, mask)


def build(args):
    art = load_keyart(args.keyart)
    if not args.keep_original_logo:
        art = erase_original_logo(art)
    scale = W / art.width
    scaled = art.resize((W, round(art.height * scale)), Image.LANCZOS)
    top = round(args.y0 * scale)
    banner = scaled.crop((0, top, W, top + H)).convert('RGBA')

    logo = Image.open(args.logo).convert('RGBA')
    lw = args.logo_width
    logo = logo.resize((lw, round(logo.height * lw / logo.width)), Image.LANCZOS)
    cy = round((EYES_SRC_Y - args.y0) * scale) if args.logo_y is None else args.logo_y
    lx, ly = W - lw - args.right_margin, cy - logo.height // 2

    # soft dark halo + drop shadow so the logo reads on top of the clouds / building
    halo = Image.new('RGBA', banner.size, (0, 0, 0, 0))
    ImageDraw.Draw(halo).ellipse((lx - 50, ly - 30, lx + lw + 50, ly + logo.height + 30), fill=(0, 0, 0, 150))
    banner.alpha_composite(halo.filter(ImageFilter.GaussianBlur(30)))
    shadow = Image.new('RGBA', banner.size, (0, 0, 0, 0))
    shadow.paste((0, 0, 0, 255), (lx + 3, ly + 4), logo.getchannel('A'))
    banner.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(5)))
    banner.alpha_composite(logo, (lx, ly))

    out = banner.convert('RGB')
    out.save(args.out, quality=args.quality, optimize=True, progressive=True)
    print(f'{args.out}: {out.size}, {os.path.getsize(args.out) // 1024} KB, logo at ({lx},{ly}) {lw}px')
    return art, out


def palette(art, banner, path):
    """Dark background, blood red (logo) and bone white (monster skin) used for the badges."""
    red = '#fe171d'   # fill of the logo (sampled from the key art: median of its red pixels)
    skin = art.crop((700, 60, 1200, 700)).convert('L')
    sk = [p for p in art.crop((700, 60, 1200, 700)).getdata() if max(p) - min(p) < 40 and sum(p) / 3 > 170]
    bone = tuple(sorted(c)[len(c) // 2] for c in zip(*sk)) if sk else (233, 229, 225)
    small = banner.resize((120, 34))
    darks = sorted(small.getdata(), key=lambda p: sum(p))[: len(small.getdata()) // 3]
    dark = tuple(sorted(c)[len(c) // 2] for c in zip(*darks))
    dark = tuple(max(d, m) for d, m in zip(dark, (11, 5, 6)))   # never pure black: keeps badge labels legible
    hexs = lambda c: '#%02x%02x%02x' % tuple(c)
    data = {'background': hexs(dark), 'accent_red': red, 'accent_bone': hexs(bone)}
    json.dump(data, open(path, 'w'), indent=2)
    print('palette', data)


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('--keyart', default=KEYART_URL, help='path or URL of the 1920x1080 key art')
    ap.add_argument('--logo', default=os.path.join(MEDIA, 'logo-nictheroy.png'))
    ap.add_argument('--out', default=os.path.join(MEDIA, 'banner.jpg'))
    ap.add_argument('--y0', type=int, default=150, help='top of the crop in key-art pixels')
    ap.add_argument('--keep-original-logo', action='store_true',
                    help='do not paint out the logo baked into the key art (only valid when y0 <= 56)')
    ap.add_argument('--logo-width', type=int, default=340)
    ap.add_argument('--logo-y', type=int, default=None, help='logo center in banner px (default: eye level)')
    ap.add_argument('--right-margin', type=int, default=28)
    ap.add_argument('--quality', type=int, default=88)
    ap.add_argument('--palette', default=os.path.join(HERE, 'palette.json'))
    a = ap.parse_args()
    art_img, banner_img = build(a)
    palette(art_img, banner_img, a.palette)
