import sys
from PIL import Image
src, out = sys.argv[1], sys.argv[2]
im = Image.open(src).convert('RGB')
def cut(box):
    c = im.crop(box).convert('RGBA'); px = c.load()
    for y in range(c.height):
        for x in range(c.width):
            r,g,b,_ = px[x,y]; d = 255 - min(r,g,b)  # darkness vs white
            a = max(0, min(255, int((d - 6) * 255 / 60)))
            # un-premultiply against white so edges stay clean
            if a and a < 255:
                f = a/255; r=int((r-255*(1-f))/f); g=int((g-255*(1-f))/f); b=int((b-255*(1-f))/f)
            px[x,y] = (max(0,min(255,r)),max(0,min(255,g)),max(0,min(255,b)),a)
    return c.crop(c.getbbox())
mark = cut((480, 50, 780, 392)); mark.save(f'{out}/mark.png')
full = cut((400, 50, 860, 650)); full.save(f'{out}/logo_full.png')
w = mark.copy(); p = w.load()
for y in range(w.height):
    for x in range(w.width):
        r,g,b,a = p[x,y]; p[x,y] = (255,255,255,a)
w.save(f'{out}/mark_white.png')
print(mark.size, full.size)
