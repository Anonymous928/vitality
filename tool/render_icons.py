"""Renders every app icon from the brand logo, assets/images/vitalite_logo.png.
Run from the repo root: python tool/render_icons.py   (needs Pillow + numpy)

The logo is a pink mark on an opaque off-white square, so the mark is keyed
out onto transparency and drawn on a white background (ic_launcher_background
in android/app/src/main/res/values/colors.xml; keep the two in sync). The
heartbeat line runs off the logo's edges, so its cut ends get round caps.

Writes:
  mipmap-*/ic_launcher_foreground.png  adaptive-icon foreground + 12+ splash
  mipmap-*/ic_launcher_monochrome.png  Android 13+ themed icon
  mipmap-*/ic_launcher.png             legacy (pre-8.0) round icon
  store/play_icon_512.png              Play listing (Play applies the mask)
  windows/runner/resources/app_icon.ico  if the Windows runner exists
"""
import os

import numpy as np
from PIL import Image, ImageDraw

LOGO = 'assets/images/vitalite_logo.png'
RES = 'android/app/src/main/res'
BG = (255, 255, 255, 255)

# Adaptive icons are 108 units across; masks show the central 72 and only a
# 66-unit circle is guaranteed visible. The whole mark fits inside that.
CANVAS, VISIBLE, SAFE_RADIUS = 108, 72, 33
DENSITIES = [('mdpi', 1), ('hdpi', 1.5), ('xhdpi', 2), ('xxhdpi', 3), ('xxxhdpi', 4)]


def _keyed_logo():
    """RGBA float array of the mark: off-white background made transparent,
    edge pixels un-blended from white so they composite exactly over it."""
    rgb = np.asarray(Image.open(LOGO).convert('RGB')).astype(np.float64)
    dist = (255 - rgb).max(axis=2) / 255  # distance from white
    # Under 0.10 is the background's faint shading; fully opaque from 0.35.
    a = np.clip((dist - 0.10) / 0.25, 0, 1)
    col = np.clip((rgb - (1 - a[..., None]) * 255) / np.where(a > 0, a, 1)[..., None], 0, 255)
    return np.dstack([col, a])


def _round_cap(px, side):
    """Replaces the line's flat cut at the left/right image edge with a round
    cap: trims the stroke square to its direction, then adds a half-disc."""
    h, w = px.shape[:2]
    a = px[..., 3]
    edge = 0 if side == 'left' else w - 1
    step = 1 if side == 'left' else -1
    # Centre line of the stroke over the 24 columns nearest the edge.
    cols = [edge + step * i for i in range(24)]
    ys = [np.nonzero(a[:, x] > 0.5)[0] for x in cols]
    centre = np.array([r.mean() for r in ys])
    slope = np.polyfit(cols, centre, 1)[0]
    u = np.array([1.0, slope]) / np.hypot(1, slope) * step  # into the image
    thickness = (ys[0].max() - ys[0].min() + 1) * abs(u[0])
    rad = thickness / 2
    colour = px[int(round(centre[0])), edge, :3]
    # Cap centre: far enough in that the square cut through it fits the image.
    cx = edge + step * rad * abs(u[1])
    cy = np.polyval(np.polyfit(cols, centre, 1), cx)
    # Pad so the cap has room outside the original edge.
    pad = int(np.ceil(rad)) + 2
    padded = np.zeros((h, w + pad, 4))
    off = pad if side == 'left' else 0
    padded[:, off:off + w] = px
    cx += off
    # Erase the stroke beyond the square cut (only near the end).
    yy, xx = np.mgrid[0:h, 0:w + pad]
    beyond = ((xx - cx) * u[0] + (yy - cy) * u[1] < 0) & (np.hypot(xx - cx, yy - cy) < thickness * 1.5)
    padded[beyond, 3] = 0
    # Half-disc, drawn 4x supersampled for a smooth edge.
    ss = 4
    disc = Image.new('L', ((w + pad) * ss, h * ss), 0)
    ImageDraw.Draw(disc).ellipse(
        [(cx - rad) * ss, (cy - rad) * ss, (cx + rad) * ss, (cy + rad) * ss], fill=255)
    da = np.asarray(disc.resize((w + pad, h), Image.LANCZOS)).astype(np.float64) / 255
    out_a = da + padded[..., 3] * (1 - da)
    blend = np.where(out_a > 0, out_a, 1)[..., None]
    padded[..., :3] = (colour * da[..., None] + padded[..., :3] * (padded[..., 3] * (1 - da))[..., None]) / blend
    padded[..., 3] = out_a
    return padded


def mark():
    """(RGBA image, centre x, centre y, radius): the mark and the circle that
    encloses it, in source pixels."""
    px = _round_cap(_round_cap(_keyed_logo(), 'left'), 'right')
    img = Image.fromarray(  # HxWx4 uint8 -> RGBA
        np.dstack([px[..., :3], px[..., 3] * 255]).round().astype(np.uint8))
    ys, xs = np.nonzero(px[..., 3] > 0.05)
    cx, cy = (xs.min() + xs.max()) / 2, (ys.min() + ys.max()) / 2
    return img, cx, cy, np.hypot(xs - cx, ys - cy).max()


def compose(src, px, view, background=None, shape='square', monochrome=False):
    """[px]-square icon showing the central [view] units of the 108-unit
    adaptive canvas, mark centred with its enclosing circle at SAFE_RADIUS."""
    img, cx, cy, r = src
    ss = 2  # render big, then downsample once
    size = px * ss
    k = SAFE_RADIUS / view * size / r
    scaled = img.convert('RGBa').resize(
        (round(img.width * k), round(img.height * k)), Image.LANCZOS).convert('RGBA')
    layer = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    layer.alpha_composite(scaled, (round(size / 2 - cx * k), round(size / 2 - cy * k)))
    if monochrome:
        alpha = layer.getchannel('A')
        layer = Image.new('RGBA', (size, size), (0, 0, 0, 255))
        layer.putalpha(alpha)
    if background is not None:
        base = Image.new('RGBA', (size, size), (0, 0, 0, 0))
        mask = Image.new('L', (size, size), 0)
        d = ImageDraw.Draw(mask)
        if shape == 'circle':
            d.ellipse([0, 0, size - 1, size - 1], fill=255)
        elif shape == 'rounded':
            d.rounded_rectangle([0, 0, size - 1, size - 1], radius=size * 0.22, fill=255)
        else:
            d.rectangle([0, 0, size, size], fill=255)
        base.paste(Image.new('RGBA', (size, size), background), (0, 0), mask)
        base.alpha_composite(layer)
        cut = Image.new('RGBA', (size, size), (0, 0, 0, 0))
        cut.paste(base, (0, 0), mask)
        layer = cut
    return layer.convert('RGBa').resize((px, px), Image.LANCZOS).convert('RGBA')


if __name__ == '__main__':
    src = mark()
    for folder, scale in DENSITIES:
        out = f'{RES}/mipmap-{folder}'
        canvas = round(CANVAS * scale)
        compose(src, canvas, CANVAS).save(f'{out}/ic_launcher_foreground.png', optimize=True)
        compose(src, canvas, CANVAS, monochrome=True).save(
            f'{out}/ic_launcher_monochrome.png', optimize=True)
        compose(src, round(48 * scale), VISIBLE, BG, 'circle').save(
            f'{out}/ic_launcher.png', optimize=True)
    # Same framing users see on the home screen; Play applies its own mask.
    compose(src, 512, VISIBLE, BG).convert('RGB').save('store/play_icon_512.png', optimize=True)
    if os.path.isdir('windows/runner/resources'):
        sizes = [256, 128, 64, 48, 32, 24, 16]
        frames = [compose(src, s, VISIBLE, BG, 'rounded') for s in sizes]
        frames[0].save('windows/runner/resources/app_icon.ico',
                       sizes=[(s, s) for s in sizes], append_images=frames[1:])
    print('ok')
