"""Build the fixed 720p artwork. The ARM guest composites focus and detail layers."""
from pathlib import Path
from math import sin
from PIL import Image, ImageDraw, ImageFont

Path("art").mkdir()
ink = "#101932"
white = "#fff8ec"
mist = "#bfcee4"
peach = "#ffbf91"
sky = Image.new("RGB", (1280, 720), ink)
draw = ImageDraw.Draw(sky)


def label(x, y, text, size, color=white, weight="Bold"):
    font = ImageFont.truetype(f"/usr/share/fonts/truetype/lato/Lato-{weight}.ttf", size)
    draw.text((x, y), text, fill=color, font=font, anchor="lm")


def save(name, image, x=0, y=0):
    with open(f"art/{name}", "wb") as out:
        out.write(f"{x} {y} {image.width} {image.height}\n".encode())
        out.write(image.tobytes("raw", "BGRX"))


# Last light over the hills.
for y in range(320):
    for x in range(1280):
        glow = max(0, 1 - ((x - 940) / 940) ** 2) * min(1, (y + 40) / 250)
        sky.putpixel((x, y), tuple(round(a + (b - a) * glow)
                                  for a, b in zip((29, 40, 81), (255, 150, 120))))
draw.ellipse((879, 71, 1001, 193), fill="#ffe2ac")
for i, color in enumerate(["#ae627d", "#714d76", "#39365e", "#202749", ink]):
    ridge = [(x, 150 + 31*i + int(24*sin(x/122+i*3) + 9*sin(x/45+i) + 3*sin(x/18)))
             for x in range(1280)]
    draw.polygon(ridge + [(1280, 350), (0, 350)], color)

draw.arc((80, 38, 118, 76), 10, 170, fill=peach, width=5)
for x in (89, 106):
    draw.ellipse((x, 49, x+4, 55), fill=peach)
label(132, 60, "Cheshire", 28)
label(78, 124, "Home", 66, weight="Heavy")
details = sky.crop((0, 238, 1280, 720))
label(80, 267, "Inputs", 26)
label(80, 455, "Apps & system", 26)
label(80, 657, "←  ↑  ↓  →    Move", 21, mist)
label(315, 657, "Enter    Select", 21, mist)
label(509, 657, "Esc    Back", 21, mist)

items = [(f"HDMI {n}", "No signal. This virtual board has no HDMI inputs.") for n in range(1, 4)]
items += [("Plex", "Plex isn’t installed. This guest runs offline."),
          ("Display", "1280 × 720   /   Virtio GPU   /   32 bits per pixel"),
          ("About", "Cheshire Virtual   /   ARM Linux   /   256 MiB RAM")]


def tile(i, focused):
    x, y = 80 + (i % 3)*382, 301 + (i // 3)*188
    fg = ink if focused else white
    accent = ink if focused else (peach if i == 3 else "#9fdcde")
    if focused:
        draw.rounded_rectangle((x-9, y-9, x+364, y+118), 23, outline=white, width=4)
    draw.rounded_rectangle((x, y, x+355, y+109), 15, white if focused else "#233251")
    label(x+108, y+54, items[i][0], 32, fg)
    a, b = x+56, y+55
    if i < 3:
        draw.line([(a+u, b+v) for u, v in [(-23,-13),(23,-13),(23,3),(14,13),
                                            (-14,13),(-23,3),(-23,-14)]], accent, 3)
        draw.line((a-13,b-3,a+13,b-3), accent, 4)
    elif i == 3:
        draw.polygon([(a+u,b+v) for u,v in [(-12,-21),(1,-21),(16,0),(1,21),(-12,21),(3,0)]], accent)
    elif i == 4:
        draw.rounded_rectangle((a-22,b-16,a+22,b+12), 4, outline=accent, width=3)
        draw.line((a-13,b+19,a+13,b+19), accent, 3)
    else:
        draw.ellipse((a-20,b-20,a+20,b+20), outline=accent, width=3)
        label(a-3, b, "i", 26, accent)
    return x-10, y-10, x+366, y+120


for i in range(len(items)):
    tile(i, False)
save("home", sky)
for i, (name, message) in enumerate(items):
    layer = sky.copy()
    draw = ImageDraw.Draw(layer)
    box = tile(i, True)
    save(f"focus{i}", layer.crop(box), *box[:2])

    panel = details.copy()
    draw = ImageDraw.Draw(panel)
    label(80, 128, name, 54, peach)
    label(80, 203, message, 34)
    label(80, 419, "Esc    Back to Home", 23, mist)
    save(f"detail{i}", panel, 0, 238)
