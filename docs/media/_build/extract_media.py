"""Extracts the README screenshots and the GIF from the official trailer.

The trailer is a public HLS stream on the island page (max 1280x720). Every frame carries a tiny
client overlay (player name + session id) in the top-left corner, so the first CROP_TOP rows are
cut from everything that gets published.

Usage (from the repository root, ffmpeg and Pillow required):
    python docs/media/_build/extract_media.py --trailer <master.m3u8 | variant_1.m3u8 | file.mp4>
Result: docs/media/01-*.jpg ... 04-*.jpg and gameplay-mac.gif
"""
import argparse
import os
import subprocess
import tempfile

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
MEDIA = os.path.dirname(HERE)
CROP_TOP = 16          # rows with the client overlay (measured: text spans y=5..12)
SRC_W, SRC_H = 1280, 720
STILL_KB = 250         # size budget per screenshot
GIF = dict(name='gameplay-mac.gif', start=63.3, dur=5.0, width=560, fps=10, colors=128, max_kb=2560)

# (file, trailer second, what it shows). Frames with the old "Toggle Flashlight" hint were dropped:
# the game now uses a torch.
STILLS = [
    ('01-rua-niteroi.jpg', 28.6, 'Niteroi street at night with a bus stop'),
    ('02-morcego.jpg', 31.5, 'red bat against the lit windows'),
    ('03-placa-neon.jpg', 43.0, 'neon sign on the warehouse facade'),
    ('04-praia-barco.jpg', 52.5, 'beach at night, boat and cabin'),
]
CROP = f'crop={SRC_W}:{SRC_H - CROP_TOP}:0:{CROP_TOP}'


def run(cmd):
    subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def still(trailer, name, t, out_dir):
    with tempfile.TemporaryDirectory() as tmp:
        png = os.path.join(tmp, 'f.png')
        run(['ffmpeg', '-y', '-ss', str(t), '-i', trailer, '-frames:v', '1', '-vf', CROP, png])
        img = Image.open(png).convert('RGB')
    out = os.path.join(out_dir, name)
    for q in (88, 84, 80, 76, 72, 68):
        img.save(out, quality=q, optimize=True, progressive=True)
        if os.path.getsize(out) <= STILL_KB * 1024:
            break
    print(f'{name}: {img.size}, q={q}, {os.path.getsize(out) // 1024} KB  ({t}s)')


def gif(trailer, out_dir, g=GIF):
    out = os.path.join(out_dir, g['name'])
    chain = f"{CROP},fps={g['fps']},scale={g['width']}:-1:flags=lanczos"
    graph = (f"{chain},split[a][b];[a]palettegen=max_colors={g['colors']}:stats_mode=diff[p];"
             f"[b][p]paletteuse=dither=bayer:bayer_scale=4:diff_mode=rectangle")
    run(['ffmpeg', '-y', '-ss', str(g['start']), '-t', str(g['dur']), '-i', trailer, '-filter_complex', graph,
         '-loop', '0', out])
    kb = os.path.getsize(out) // 1024
    print(f"{g['name']}: {kb} KB ({g['start']}s +{g['dur']}s, {g['fps']} fps)" + ('  OVER BUDGET' if kb > g['max_kb'] else ''))


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('--trailer', required=True, help='HLS playlist URL or local video file')
    ap.add_argument('--out', default=MEDIA)
    a = ap.parse_args()
    for name, t, _ in STILLS:
        still(a.trailer, name, t, a.out)
    gif(a.trailer, a.out)
