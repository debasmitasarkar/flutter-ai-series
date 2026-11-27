# Generates 24 test "photos": 4000x3000 JPEGs, smooth scenes plus sensor-like noise.
# Noise level varies so file sizes range from small to large, like real phone photos.
import random, sys, os
from PIL import Image, ImageDraw, ImageFilter, ImageChops, ImageFont
out = sys.argv[1]; os.makedirs(out, exist_ok=True)
W, H = 4000, 3000
for i in range(24):
    rnd = random.Random(i)
    small = Image.new('RGB', (400, 300))
    d = ImageDraw.Draw(small)
    top = [rnd.randint(40, 200) for _ in range(3)]; bot = [rnd.randint(20, 160) for _ in range(3)]
    for y in range(300):
        t = y / 299
        d.line([(0, y), (400, y)], fill=tuple(int(top[c] * (1 - t) + bot[c] * t) for c in range(3)))
    for _ in range(14):
        x, y, r = rnd.randint(0, 400), rnd.randint(60, 300), rnd.randint(15, 90)
        d.ellipse([x - r, y - r, x + r, y + r], fill=tuple(rnd.randint(0, 255) for _ in range(3)))
    small = small.filter(ImageFilter.GaussianBlur(3))
    img = small.resize((W, H), Image.BICUBIC)
    noise = (i % 6) * 2 + 1
    n = Image.effect_noise((W, H), noise).convert('RGB')
    img = ImageChops.add(img, n, scale=1, offset=-128)
    # Sharp, full-resolution detail (a fence of thin posts and a big label), like edges in a real photo.
    d = ImageDraw.Draw(img)
    for x in range(200, 3800, 36):
        d.rectangle([x, 1900, x + 10, 2700], fill=(245, 245, 235))
    d.rectangle([200, 1880, 3800, 1900], fill=(245, 245, 235)); d.rectangle([200, 2300, 3800, 2316], fill=(245, 245, 235))
    font = ImageFont.load_default(size=520)
    d.text((2000, 900), f'#{i + 1:02d}', font=font, fill=(255, 255, 255), anchor='mm', stroke_width=14, stroke_fill=(20, 20, 20))
    p = f'{out}/photo_{i:02d}.jpg'
    img.save(p, quality=85)
    print(p, os.path.getsize(p))
