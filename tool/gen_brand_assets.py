"""Regenerates Android launcher icons + native splash logo from assets/images/brand-mark.png.
Usage: python tool/gen_brand_assets.py [--preview <out.png>]   (Android set)
       python tool/gen_brand_assets.py --ios                    (iOS AppIcon set only)
Brand tokens: blue #1E75BB, white. Run from the repo root."""
import sys, os, json
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RES = os.path.join(ROOT, 'android/app/src/main/res')
IOS_ICONS = os.path.join(ROOT, 'ios/Runner/Assets.xcassets/AppIcon.appiconset')
BLUE = (0x1E, 0x75, 0xBB, 255)
WHITE = (255, 255, 255, 255)
MARK = Image.open(os.path.join(ROOT, 'assets/images/brand-mark.png')).convert('RGBA')
DENS = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}
SS = 4  # supersample

def mark(width_px):
    h = round(width_px * MARK.height / MARK.width)
    return MARK.resize((round(width_px), h), Image.LANCZOS)

def mark_alpha_silhouette(width_px, color=WHITE):
    m = mark(width_px)
    a = m.getchannel('A')
    out = Image.new('RGBA', m.size, color[:3] + (0,))
    out.putalpha(a)
    return out

def rrect(size, radius, fill):
    im = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    ImageDraw.Draw(im).rounded_rectangle([0, 0, size - 1, size - 1], radius=radius, fill=fill)
    return im

def paste_center(base, layer, dx=0, dy=0):
    base.alpha_composite(layer, ((base.width - layer.width) // 2 + dx, (base.height - layer.height) // 2 + dy))

def down(im, size):
    return im.resize(size if isinstance(size, tuple) else (size, size), Image.LANCZOS)

# --- designs (units are dp on a 108dp adaptive canvas) ---
CARD = 56      # white tile inside the 72dp visible / 66dp safe area
CARD_R = 20
MARK_W = 40

def adaptive_fg(px):
    """108dp canvas, transparent: white rounded tile + colour mark (centred)."""
    s = px / 108 * SS
    cv = Image.new('RGBA', (round(108 * s), round(108 * s)), (0, 0, 0, 0))
    paste_center(cv, rrect(round(CARD * s), round(CARD_R * s), WHITE))
    paste_center(cv, mark(MARK_W * s))
    return down(cv, px)

def adaptive_mono(px):
    s = px / 108 * SS
    cv = Image.new('RGBA', (round(108 * s), round(108 * s)), (0, 0, 0, 0))
    paste_center(cv, mark_alpha_silhouette(54 * s))
    return down(cv, px)

def legacy(px):
    """Full-bleed legacy icon: blue rounded square + white tile + mark (48dp base)."""
    s = px * SS
    cv = rrect(s, round(s * 0.22), BLUE)
    paste_center(cv, rrect(round(s * 0.70), round(s * 0.2), WHITE))
    paste_center(cv, mark(s * 0.52))
    return down(cv, px)

def store(px=512):
    s = px * SS
    cv = Image.new('RGBA', (s, s), BLUE)
    paste_center(cv, rrect(round(s * 0.62), round(s * 0.18), WHITE))
    paste_center(cv, mark(s * 0.44))
    return down(cv, px)

def save(im, rel):
    p = os.path.join(RES, rel)
    os.makedirs(os.path.dirname(p), exist_ok=True)
    im.save(p, optimize=True)

def ios_icon(px):
    """iOS icon: square, opaque (no alpha), no pre-rounded corners (iOS masks it).
    Blue full-bleed background + white rounded tile + colour mark, same look as the Android icon."""
    s = px * SS
    cv = Image.new('RGBA', (s, s), BLUE)
    paste_center(cv, rrect(round(s * 0.62), round(s * 0.18), WHITE))
    paste_center(cv, mark(s * 0.44))
    return down(cv, px).convert('RGB')

def main_ios():
    """Writes every size listed in AppIcon.appiconset/Contents.json (size x scale)."""
    with open(os.path.join(IOS_ICONS, 'Contents.json'), encoding='utf-8') as f:
        images = json.load(f)['images']
    for img in images:
        side = float(img['size'].split('x')[0]) * int(img['scale'].rstrip('x'))
        ios_icon(round(side)).save(os.path.join(IOS_ICONS, img['filename']), optimize=True)

def main():
    if '--ios' in sys.argv:
        main_ios()
        return
    for d, f in DENS.items():
        save(adaptive_fg(round(108 * f)), f'drawable-{d}/ic_launcher_foreground.png')
        save(adaptive_mono(round(108 * f)), f'drawable-{d}/ic_launcher_monochrome.png')
        save(legacy(round(48 * f)), f'mipmap-{d}/ic_launcher.png')
    if '--preview' in sys.argv:
        preview(sys.argv[sys.argv.index('--preview') + 1])

def preview(out):
    W, H = 1700, 900
    sheet = Image.new('RGBA', (W, H), (236, 240, 245, 255))
    big_fg = adaptive_fg(432)
    full = Image.new('RGBA', (432, 432), BLUE); full.alpha_composite(big_fg)
    vis = full.crop((72, 72, 360, 360))  # 72dp visible area at 4x
    x = 30
    for shape in ('circle', 'squircle', 'square'):
        m = Image.new('L', (288, 288), 0); d = ImageDraw.Draw(m)
        if shape == 'circle': d.ellipse([0, 0, 287, 287], fill=255)
        elif shape == 'squircle': d.rounded_rectangle([0, 0, 287, 287], radius=84, fill=255)
        else: d.rounded_rectangle([0, 0, 287, 287], radius=12, fill=255)
        c = vis.copy(); c.putalpha(m); sheet.alpha_composite(c, (x, 30)); x += 310
    # safe-zone check (66dp circle) on the 108dp canvas
    ov = full.copy(); d = ImageDraw.Draw(ov); d.ellipse([ (432-264)//2, (432-264)//2, (432+264)//2, (432+264)//2 ], outline=(255, 0, 255, 255), width=2)
    sheet.alpha_composite(ov.resize((288, 288), Image.LANCZOS), (x, 30)); x += 310
    # themed (monochrome) icon
    tb = Image.new('RGBA', (288, 288), (205, 224, 242, 255)); mono = adaptive_mono(432).crop((72, 72, 360, 360))
    tint = Image.new('RGBA', mono.size, (13, 58, 99, 0)); tint.putalpha(mono.getchannel('A')); tb.alpha_composite(tint)
    m = Image.new('L', (288, 288), 0); ImageDraw.Draw(m).ellipse([0, 0, 287, 287], fill=255); tb.putalpha(m)
    sheet.alpha_composite(tb, (x, 30))
    # legacy sizes and 512 store icon
    y = 380; x2 = 30
    for px in (192, 144, 96, 72, 48):
        sheet.alpha_composite(legacy(px), (x2, y + (192 - px))); x2 += px + 24
    sheet.alpha_composite(store(512).resize((300, 300), Image.LANCZOS), (30, 600)) if False else None
    sheet.alpha_composite(store(512).resize((256, 256), Image.LANCZOS), (30, 620))
    sheet.convert('RGB').save(out)

if __name__ == '__main__':
    main()
