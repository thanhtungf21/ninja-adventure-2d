#!/usr/bin/env python3
"""Dựng 9 mockup so sánh 3 hướng giao diện (Hiện tại / kiểu Hollow Knight / kiểu Ori).

Chạy từ gốc repo:  python3 docs/research/map-ui-mockups/build.py
Cần google-chrome (headless) và Pillow. Địa hình lấy từ terrain thật của các scene
world/prototype/maps/*.tscn để so sánh công bằng giữa ba hướng.
Đây là mockup minh họa hướng đi, không phải tài nguyên đã duyệt.
"""
import os
import subprocess
import tempfile
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
OUT = os.path.dirname(os.path.abspath(__file__))
TMP = tempfile.mkdtemp(prefix="map-ui-")

# ---------------------------------------------------------------- data (từ scene thật)
REGIONS = {
    "village": dict(name="Làng Đồi Gió", color="#bac28a",
                    terrain=[(-40, 448, 1040, 110), (257, 341, 140, 24)]),
    "forest": dict(name="Rừng Bờ Suối", color="#85b9a3",
                   terrain=[(-40, 430, 484, 125), (684, 430, 316, 125), (483, 470, 40, 18),
                            (553, 459, 38, 18), (627, 469, 36, 18), (218, 307, 148, 22)]),
    "cave": dict(name="Hang Rễ Cổ", color="#81a9ba",
                 terrain=[(-40, 300, 224, 240), (184, 478, 816, 84), (595, 327, 42, 151),
                          (748, 267, 39, 211), (787, 267, 213, 211), (511, 407, 84, 71)]),
    "temple": dict(name="Đền Trăng", color="#b9a1c9",
                   terrain=[(-40, 456, 1040, 104), (251, 371, 145, 28), (479, 307, 157, 28),
                            (706, 359, 182, 30)]),
    "snow": dict(name="Đèo Tuyết", color="#b5d6e1",
                 terrain=[(-40, 450, 345, 110), (358, 422, 174, 138), (568, 372, 182, 188),
                          (793, 328, 207, 232)]),
    "desert": dict(name="Sa Mạc Đá Đỏ", color="#dcac80",
                   terrain=[(-40, 448, 1040, 112), (232, 376, 133, 18), (440, 316, 135, 18),
                            (692, 342, 174, 22)]),
}
# marker Rừng Bờ Suối: (kind, x, y, nhãn)
FOREST_MARKERS = [
    ("exit", 56, 430, "Về Làng Đồi Gió"), ("tree", 192, 430, "Cây leo"),
    ("cache", 306, 307, "Rương trên cành"), ("trainer", 330, 430, "Học Lướt Gió"),
    ("lantern", 398, 430, "Đèn Bờ Suối"), ("exit", 758, 430, "Tới Đền Trăng"),
    ("exit", 898, 430, "Tới Hang Rễ Cổ"),
]
PLAYER = (430, 430)
BOUNDS = (-40, 150, 1040, 404)  # x, y, w, h trong tọa độ khu
# bố cục thế giới dùng chung cho B và C (góc trái-trên của mỗi vùng, đơn vị màn hình)
WORLD_POS = {"village": (60, 205), "forest": (250, 205), "temple": (250, 335),
             "cave": (440, 262), "snow": (440, 120), "desert": (630, 120)}
WORLD_SCALE = 0.17
WORLD_LINKS = [("village", "forest"), ("forest", "cave"), ("forest", "temple"),
               ("cave", "snow"), ("snow", "desert")]

BG = "file://" + os.path.join(TMP, "forest_bg.png")
BAMBOO = "file://" + os.path.join(ROOT, "art", "bamboo_backdrop.png")


def prep_backgrounds():
    im = Image.open(os.path.join(ROOT, "art", "forest_reference.png")).convert("RGB")
    im.crop((0, 0, 1182, 650)).resize((960, 540), Image.NEAREST).save(os.path.join(TMP, "forest_bg.png"))


# ---------------------------------------------------------------- helpers
def page(body, css="", bg="#101c24"):
    return f"""<!doctype html><html><head><meta charset="utf-8"><style>
html,body{{margin:0;width:960px;height:540px;overflow:hidden;background:{bg};}}
*{{box-sizing:border-box}}
.sans{{font-family:'Noto Sans',sans-serif}} .serif{{font-family:'Noto Serif',serif}}
.abs{{position:absolute}}
{css}</style></head><body class="sans">{body}</body></html>"""


def tx(x, y, ox, oy, s, bx=BOUNDS[0], by=BOUNDS[1]):
    return ox + (x - bx) * s, oy + (y - by) * s


def icon(kind, cx, cy, size=14, color="#e5eedf", stroke="#101c24"):
    """Glyph SVG nhỏ, vẽ quanh (cx, cy)."""
    r = size / 2
    if kind == "lantern":
        return (f'<g transform="translate({cx},{cy})"><rect x="{-r*.55}" y="{-r*.75}" width="{r*1.1}" height="{r*1.4}" rx="2" fill="{color}" stroke="{stroke}" stroke-width="1.2"/>'
                f'<line x1="{-r*.75}" y1="{-r*.8}" x2="{r*.75}" y2="{-r*.8}" stroke="{color}" stroke-width="1.6"/>'
                f'<line x1="{-r*.75}" y1="{r*.75}" x2="{r*.75}" y2="{r*.75}" stroke="{color}" stroke-width="1.6"/></g>')
    if kind == "exit":
        return (f'<g transform="translate({cx},{cy})"><rect x="{-r*.7}" y="{-r}" width="{r*1.4}" height="{r*2}" rx="{r*.7}" fill="none" stroke="{color}" stroke-width="1.6"/>'
                f'<path d="M{-r*.3},0 L{r*.35},0 M{r*.05},{-r*.35} L{r*.4},0 L{r*.05},{r*.35}" stroke="{color}" stroke-width="1.5" fill="none"/></g>')
    if kind == "station":
        return (f'<g transform="translate({cx},{cy})"><circle r="{r}" fill="none" stroke="{color}" stroke-width="1.6"/>'
                f'<circle r="{r*.45}" fill="{color}"/></g>')
    if kind == "tree":
        return (f'<g transform="translate({cx},{cy})"><path d="M0,{r} L0,{-r*.2}" stroke="{color}" stroke-width="2"/>'
                f'<circle cy="{-r*.35}" r="{r*.6}" fill="{color}"/></g>')
    if kind == "cache":
        return (f'<g transform="translate({cx},{cy})"><rect x="{-r*.8}" y="{-r*.5}" width="{r*1.6}" height="{r*1.1}" fill="{color}" stroke="{stroke}"/>'
                f'<line x1="{-r*.8}" y1="{-r*.05}" x2="{r*.8}" y2="{-r*.05}" stroke="{stroke}" stroke-width="1.2"/></g>')
    if kind == "trainer":
        return (f'<g transform="translate({cx},{cy})"><path d="M{-r},{-r*.3} Q0,{-r} {r},{-r*.3} M{-r*.8},{r*.2} Q0,{-r*.4} {r*.8},{r*.2} M{-r*.5},{r*.65} Q0,{r*.2} {r*.5},{r*.65}" stroke="{color}" stroke-width="1.5" fill="none"/></g>')
    if kind == "pin":
        return (f'<g transform="translate({cx},{cy})"><path d="M0,{r} L{-r*.55},{-r*.1} A{r*.6},{r*.6} 0 1 1 {r*.55},{-r*.1} Z" fill="{color}" stroke="{stroke}"/></g>')
    if kind == "player":
        return f'<g transform="translate({cx},{cy})"><path d="M0,{-r} L{r*.85},{r*.7} L{-r*.85},{r*.7} Z" fill="{color}" stroke="{stroke}"/></g>'
    if kind == "quest":
        return f'<g transform="translate({cx},{cy}) rotate(45)"><rect x="{-r*.6}" y="{-r*.6}" width="{r*1.2}" height="{r*1.2}" fill="{color}" stroke="{stroke}"/></g>'
    return ""


def mask_cavity(mid, rid, ox, oy, s):
    bx, by, bw, bh = BOUNDS
    rects = "".join(f'<rect x="{tx(x, y, ox, oy, s)[0]:.1f}" y="{tx(x, y, ox, oy, s)[1]:.1f}" width="{w*s:.1f}" height="{h*s:.1f}" fill="black"/>'
                    for x, y, w, h in REGIONS[rid]["terrain"])
    return f'<mask id="{mid}"><rect x="{ox}" y="{oy}" width="{bw*s}" height="{bh*s}" fill="white"/>{rects}</mask>'


def terrain_rects(rid, ox, oy, s, attrs):
    out = []
    bx, by, bw, bh = BOUNDS
    for x, y, w, h in REGIONS[rid]["terrain"]:
        X, Y = tx(x, y, ox, oy, s)
        # cắt phần ngoài BOUNDS
        X2, Y2 = min(X + w * s, ox + bw * s), min(Y + h * s, oy + bh * s)
        X = max(X, ox)
        out.append(f'<rect x="{X:.1f}" y="{Y:.1f}" width="{X2-X:.1f}" height="{Y2-Y:.1f}" {attrs}/>')
    return "".join(out)


# ================================================================ A. HIỆN TẠI
def widget(x, y, w, h, extra=""):
    return (f'<div class="abs" style="left:{x+1}px;top:{y+2}px;width:{w}px;height:{h}px;background:rgba(13,23,23,.42)"></div>'
            f'<div class="abs" style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;background:#202d34;border:1px solid rgba(86,108,102,.72);{extra}"></div>')


def hud_a():
    b = f'<img class="abs" src="{BG}" style="left:0;top:0;width:960px;height:540px;image-rendering:pixelated">'
    b += widget(21, 18, 174, 56)
    for i, (lbl, col, ratio, val) in enumerate([("♥", "#ed947c", .8, "8/10"), ("✦", "#8acbdf", .55, "33/60")]):
        y = 27 + i * 16
        b += f'<div class="abs" style="left:28px;top:{y-2}px;color:{col};font-size:12px">{lbl}</div>'
        b += f'<div class="abs" style="left:49px;top:{y}px;width:78px;height:7px;background:#162228"></div>'
        b += f'<div class="abs" style="left:49px;top:{y}px;width:{78*ratio}px;height:7px;background:{col};filter:brightness(.82);border-top:2px solid {col}"></div>'
        b += f'<div class="abs" style="left:130px;top:{y-4}px;width:54px;text-align:right;color:#fff1d9;font-size:11px">{val}</div>'
    b += '<div class="abs" style="left:32px;top:56px;color:#efbe7c;font-size:11px">Cấp 3</div>'
    b += '<div class="abs" style="left:70px;top:61px;width:57px;height:3px;background:#3c5259"><div style="width:60%;height:3px;background:#efbe7c"></div></div>'
    obj = "Hạ Nấm Lùn để mở đường qua bậc đá"
    b += widget(300, 20, 360, 30)
    b += f'<div class="abs" style="left:309px;top:24px;color:#efbe7c;font-size:15px">❖</div><div class="abs" style="left:332px;top:25px;color:#fff1d9;font-size:14px">{obj}</div>'
    for x, lbl, g in [(816, "Túi", "▣"), (888, "Bản đồ", "▤")]:
        b += widget(x, 18, 51, 48)
        b += f'<div class="abs" style="left:{x}px;top:20px;width:51px;text-align:center;color:#efbe7c;font-size:19px">{g}</div>'
        b += f'<div class="abs" style="left:{x}px;top:47px;width:51px;text-align:center;color:#fff1d9;font-size:11px">{lbl}</div>'
    for i, (k, g, c, cost, cd) in enumerate([("K", "≋", "#9bdfbd", 10, 0), ("U", "◎", "#efbe7c", 20, .45), ("I", "✚", "#a9deb0", 15, 0), ("O", "🔒", "#bdcdc2", None, 0)]):
        x = 369 + i * 56
        b += widget(x, 477, 53, 47)
        b += f'<div class="abs" style="left:{x}px;top:489px;width:53px;text-align:center;color:{c};font-size:22px">{g}</div>'
        if cd:
            b += f'<div class="abs" style="left:{x+2}px;top:479px;width:49px;height:{43*cd}px;background:rgba(15,26,28,.8)"></div><div class="abs" style="left:{x}px;top:490px;width:53px;text-align:center;color:#fff1d9;font-size:16px">2.4</div>'
        b += f'<div class="abs" style="left:{x+7}px;top:479px;color:#fff1d9;font-size:12px">{k}</div>'
        if cost:
            b += f'<div class="abs" style="left:{x}px;top:480px;width:47px;text-align:right;color:#8acbdf;font-size:11px">{cost}</div>'
            b += f'<div class="abs" style="left:{x+2}px;top:479px;width:49px;height:2px;background:#9bdfbd"></div>'
    b += widget(21, 503, 277, 21)
    b += '<div class="abs" style="left:29px;top:505px;color:#bdcdc2;font-size:12px">A/D  Đi    Space  Nhảy    J  Chém    L  Đỡ</div>'
    return page(b)


def map_chrome_a(title, zoom, footer1, footer2):
    b = f'<div class="abs" style="left:24px;top:12px;color:#e5eedf;font-size:26px">{title}</div>'
    for x, w, t in [(24, 90, "Thế giới"), (120, 108, "Khu hiện tại"), (696, 40, "−"), (809, 40, "+"), (857, 79, "Đóng")]:
        b += f'<div class="abs" style="left:{x}px;top:54px;width:{w}px;height:30px;background:#18262e;color:#e5eedf;font-size:15px;text-align:center;line-height:30px">{t}</div>'
    b += f'<div class="abs" style="left:746px;top:59px;color:#e5eedf;font-size:16px">{zoom}</div>'
    b += f'<div class="abs" style="left:24px;top:470px;color:#e5eedf;font-size:16px">{footer1}</div>'
    b += f'<div class="abs" style="left:24px;top:490px;color:#9fb5b3;font-size:13px">{footer2}</div>'
    b += '<div class="abs" style="left:24px;top:512px;color:#9fb5b3;font-size:13px">Kéo / mũi tên · Cuộn / + − thu phóng · Q/E chọn vùng · F định vị · Chuột phải ghim · Esc đóng</div>'
    return b


def area_a():
    ox, oy, s = 24, 60, 912 / 1040
    svg = f'<svg class="abs" style="left:0;top:0" width="960" height="540"><rect x="24.5" y="94.5" width="912" height="360" fill="#203740" stroke="#3d5d66"/>'
    svg += '<clipPath id="f"><rect x="24" y="94" width="912" height="360"/></clipPath><g clip-path="url(#f)">'
    for x, y, w, h in REGIONS["forest"]["terrain"]:
        X, Y = tx(x, y, ox, oy, s)
        svg += f'<rect x="{X:.1f}" y="{Y:.1f}" width="{w*s:.1f}" height="{h*s:.1f}" fill="#3d5249"/><rect x="{X:.1f}" y="{Y:.1f}" width="{w*s:.1f}" height="1.5" fill="#92d6c0"/>'
    svg += '<rect x="24" y="94" width="117" height="85" fill="#18272e"/><rect x="846" y="94" width="90" height="85" fill="#18272e"/></g>'
    glyph = {"exit": ("#e5eedf", "□"), "tree": ("#d6c29a", "◆"), "cache": ("#ffc483", "◆"), "trainer": ("#c6a9e8", "◆"), "lantern": ("#ffc483", "●")}
    html = ""
    for k, x, y, _ in FOREST_MARKERS:
        X, Y = tx(x, y, ox, oy, s)
        c, g = glyph[k]
        html += f'<div class="abs" style="left:{X-9}px;top:{Y-31}px;width:18px;height:18px;border-radius:9px;background:#14222a;color:{c};font-size:11px;text-align:center;line-height:18px">{g}</div>'
    X, Y = tx(*PLAYER, ox, oy, s)
    html += f'<div class="abs" style="left:{X-7}px;top:{Y-31}px;color:#fff;font-size:15px">▲</div>'
    svg += "</svg>"
    return page(svg + html + map_chrome_a("Rừng Bờ Suối", "117%", "Chọn một biểu tượng để xem chi tiết.",
                                           "▲ Vị trí   ● Checkpoint   ◆ Trạm   □ Lối đi   ⚑ Ghim"))


def world_a():
    boxes = {"village": (108, 180), "forest": (300, 212), "cave": (488, 248), "temple": (310, 361), "snow": (509, 113), "desert": (690, 151)}
    svg = '<svg class="abs" style="left:0;top:0" width="960" height="540"><rect x="24.5" y="94.5" width="912" height="360" fill="#16252c" stroke="#33505a"/>'
    for i in range(10):
        for j in range(5):
            svg += f'<circle cx="{55+i*90}" cy="{125+j*70}" r="1" fill="#3a5560"/>'
    for a, c in WORLD_LINKS:
        ax, ay = boxes[a]; cx, cy = boxes[c]
        svg += f'<line x1="{ax+83}" y1="{ay+26}" x2="{cx+83}" y2="{cy+26}" stroke="#7d9e9c" stroke-width="2"/>'
    svg += '<path d="M191,232 L191,333 L531,333 L553,300" stroke="#ffc483" stroke-width="2" fill="none"/></svg>'
    html = ""
    for rid, (x, y) in boxes.items():
        col = REGIONS[rid]["color"]
        cur = rid == "forest"
        html += (f'<div class="abs" style="left:{x}px;top:{y}px;width:166px;height:52px;background:{"#2a4148" if cur else "#1e3038"};border:{2 if cur else 1}px solid {col};padding:5px 9px">'
                 f'<div style="color:{col};font-size:15px;font-weight:600">{REGIONS[rid]["name"]}</div>'
                 f'<div style="color:{"#fff" if cur else "#9fb5b3"};font-size:12px">{"Đang ở đây" if cur else "Đã đến"}</div></div>')
    return page(svg + html + map_chrome_a("Bản đồ thế giới", "100%", "Rừng Bờ Suối · đã khám phá",
                                           "● Checkpoint   ◆ Trạm   – Đường tắt đã mở") +
                '<div class="abs" style="left:655px;top:466px;width:120px;height:32px;background:#18262e;color:#e5eedf;text-align:center;line-height:32px">Xem vùng</div>')


# ================================================================ B. KIỂU HOLLOW KNIGHT (bản đồ mực)
BONE = "#dcd0b4"
SEAL = "#c4553e"
HK_DEFS = f"""<defs>
<filter id="ink" x="-5%" y="-5%" width="110%" height="110%">
  <feMorphology in="SourceAlpha" operator="dilate" radius="1.6" result="d"/>
  <feComposite in="d" in2="SourceAlpha" operator="out" result="edge"/>
  <feFlood flood-color="{BONE}"/><feComposite in2="edge" operator="in" result="line"/>
  <feMerge result="m"><feMergeNode in="SourceGraphic"/><feMergeNode in="line"/></feMerge>
  <feTurbulence type="fractalNoise" baseFrequency="0.035" numOctaves="2" seed="7" result="n"/>
  <feDisplacementMap in="m" in2="n" scale="3.2" xChannelSelector="R" yChannelSelector="G"/>
</filter>
<filter id="wob"><feTurbulence type="fractalNoise" baseFrequency="0.05" numOctaves="2" seed="3" result="n"/><feDisplacementMap in="SourceGraphic" in2="n" scale="2.4"/></filter>
<radialGradient id="vig" cx="50%" cy="45%" r="70%"><stop offset="55%" stop-color="#000" stop-opacity="0"/><stop offset="100%" stop-color="#000" stop-opacity=".75"/></radialGradient>
<filter id="paper"><feTurbulence type="fractalNoise" baseFrequency="0.9" numOctaves="3" seed="2"/><feColorMatrix values="0 0 0 0 .55  0 0 0 0 .6  0 0 0 0 .65  0 0 0 .06 0"/></filter>
</defs>"""


def hk_backdrop():
    return ('<rect width="960" height="540" fill="#0c1418"/>'
            '<rect width="960" height="540" filter="url(#paper)"/>'
            '<rect width="960" height="540" fill="url(#vig)"/>')


def hk_title(text, sub, y=40):
    return (f'<div class="abs serif" style="left:0;top:{y}px;width:960px;text-align:center;color:{BONE};font-size:26px;letter-spacing:6px">{text}</div>'
            f'<svg class="abs" style="left:280px;top:{y+38}px" width="400" height="14"><g filter="url(#wob)" stroke="{BONE}" fill="none" stroke-width="1.4">'
            f'<path d="M10,7 Q100,1 175,7"/><path d="M225,7 Q300,13 390,7"/><path d="M193,7 l7,-5 l7,5 l-7,5z" fill="{BONE}"/></g></svg>'
            f'<div class="abs serif" style="left:0;top:{y+54}px;width:960px;text-align:center;color:#8e9a96;font-size:12px;font-style:italic">{sub}</div>')


def seal(cx, cy, glyph="lantern", size=20):
    return (f'<rect x="{cx-size/2}" y="{cy-size/2}" width="{size}" height="{size}" rx="3" fill="{SEAL}" filter="url(#wob)"/>'
            + icon(glyph, cx, cy, size * .62, color="#f3e6cc", stroke=SEAL))


def area_b():
    ox, oy, s = 70, 130, 820 / 1040
    bx, by, bw, bh = BOUNDS
    svg = f'<svg class="abs" style="left:0;top:0" width="960" height="540">{HK_DEFS}{hk_backdrop()}'
    svg += mask_cavity("cav", "forest", ox, oy, s)
    # phần đã vẽ (x khu < 700) và phần nét chì chưa cập nhật
    cut = tx(700, 0, ox, oy, s)[0]
    svg += f'<clipPath id="drawn"><rect x="0" y="0" width="{cut}" height="540"/></clipPath>'
    svg += f'<clipPath id="pencil"><rect x="{cut}" y="0" width="960" height="540"/></clipPath>'
    svg += f'<g clip-path="url(#drawn)"><g filter="url(#ink)"><rect x="{ox}" y="{oy}" width="{bw*s}" height="{bh*s}" fill="#1b2a30" mask="url(#cav)"/></g></g>'
    svg += f'<g clip-path="url(#pencil)" opacity=".5"><rect x="{ox}" y="{oy}" width="{bw*s}" height="{bh*s}" fill="none" mask="url(#cav)"/>'
    svg += terrain_rects("forest", ox, oy, s, f'fill="none" stroke="{BONE}" stroke-width="1" stroke-dasharray="3 4"')
    svg += "</g>"
    # nước dưới vực
    wx0, wy = tx(444, 520, ox, oy, s)
    for i in range(3):
        svg += f'<path d="M{wx0+8},{wy+i*9} q12,-5 24,0 t24,0 t24,0 t24,0 t24,0 t24,0 t24,0" stroke="#6f8f99" stroke-width="1.2" fill="none" filter="url(#wob)"/>'
    # thang leo cây
    tx0, ty0 = tx(200, 307, ox, oy, s); _, ty1 = tx(200, 430, ox, oy, s)
    svg += f'<g stroke="{BONE}" stroke-width="1.2" filter="url(#wob)"><line x1="{tx0}" y1="{ty0}" x2="{tx0}" y2="{ty1}"/><line x1="{tx0+8}" y1="{ty0}" x2="{tx0+8}" y2="{ty1}"/>'
    svg += "".join(f'<line x1="{tx0}" y1="{ty0+k*12}" x2="{tx0+8}" y2="{ty0+k*12}"/>' for k in range(1, 9)) + "</g>"
    # dấu
    for k, x, y, _ in FOREST_MARKERS:
        X, Y = tx(x, y, ox, oy, s)
        if x > 700:
            continue
        if k == "lantern":
            svg += seal(X, Y - 16)
        elif k == "exit":
            svg += icon("exit", X, Y - 14, 16, color=BONE, stroke="#0c1418")
        elif k == "cache":
            svg += f'<text x="{X}" y="{Y-8}" fill="{BONE}" font-family="Noto Serif" font-size="15" text-anchor="middle">?</text>'
    X, Y = tx(*PLAYER, ox, oy, s)
    svg += f'<g transform="translate({X+10},{Y-14})"><circle r="7" fill="#0c1418" stroke="{BONE}" stroke-width="1.4"/><circle r="2.6" fill="{BONE}"/></g>'
    px, py = tx(150, 430, ox, oy, s)
    svg += f'<g filter="url(#wob)" stroke="{SEAL}" stroke-width="2.2"><line x1="{px-6}" y1="{py-20}" x2="{px+6}" y2="{py-8}"/><line x1="{px+6}" y1="{py-20}" x2="{px-6}" y2="{py-8}"/></g>'
    svg += "</svg>"
    html = hk_title("RỪNG BỜ SUỐI", "Thầy Vẽ Bản Đồ đã phác phần này · cập nhật khi nghỉ ở đèn")
    nx = tx(830, 0, ox, oy, s)[0]
    html += f'<div class="abs serif" style="left:{nx-60}px;top:230px;width:150px;color:#a59c87;font-size:12px;font-style:italic;text-align:center">nét chì — chưa ghi vào bản đồ.<br>Nghỉ ở đèn để vẽ.</div>'
    html += '<div class="abs serif" style="left:28px;top:300px;color:#7f8a86;font-size:12px;font-style:italic">← Làng Đồi Gió</div>'
    html += '<div class="abs serif" style="left:840px;top:440px;color:#7f8a86;font-size:12px;font-style:italic">Hang Rễ Cổ →</div>'
    html += '<div class="abs serif" style="left:600px;top:470px;color:#7f8a86;font-size:12px;font-style:italic">↓ Đền Trăng</div>'
    leg = [("seal", "Đèn nghỉ"), ("exit", "Lối ra"), ("?", "Chưa rõ"), ("x", "Ghim của bạn")]
    html += f'<div class="abs serif" style="left:44px;top:470px;color:{BONE};font-size:13px;line-height:20px">'
    html += "&nbsp;&nbsp;&nbsp;".join(f'<span style="color:{SEAL if k in ("seal","x") else BONE}">{"▣" if k=="seal" else "◫" if k=="exit" else "?" if k=="?" else "✕"}</span> {t}' for k, t in leg)
    html += '</div><div class="abs serif" style="left:44px;top:494px;color:#7f8a86;font-size:12px;font-style:italic">La Bàn Gió đang đeo — hiện vị trí của bạn</div>'
    html += '<div class="abs sans" style="left:640px;top:508px;width:290px;text-align:right;color:#5f6b68;font-size:11px">Q/E đổi vùng · Chuột phải ghim · Esc đóng</div>'
    return page(svg + html, bg="#0c1418")


def world_b():
    s = WORLD_SCALE
    bx, by, bw, bh = BOUNDS
    svg = f'<svg class="abs" style="left:0;top:0" width="960" height="540">{HK_DEFS}{hk_backdrop()}'
    # hành lang nối
    def anchor(r, side):
        x, y = WORLD_POS[r]
        return {"r": (x + bw * s, y + bh * s * .62), "l": (x, y + bh * s * .62),
                "b": (x + bw * s * .5, y + bh * s), "t": (x + bw * s * .5, y)}[side]
    links = [("village", "r", "forest", "l"), ("forest", "r", "cave", "l"), ("forest", "b", "temple", "t"),
             ("cave", "t", "snow", "b"), ("snow", "r", "desert", "l")]
    for a, sa, c, sc in links:
        (x1, y1), (x2, y2) = anchor(a, sa), anchor(c, sc)
        dash = ' stroke-dasharray="4 5" opacity=".45"' if c == "desert" else ""
        mx = (x1 + x2) / 2
        d = f"M{x1},{y1} C{mx},{y1} {mx},{y2} {x2},{y2}" if sa in "rl" else f"M{x1},{y1} C{x1},{(y1+y2)/2} {x2},{(y1+y2)/2} {x2},{y2}"
        svg += f'<path d="{d}" stroke="{BONE}" stroke-width="7" fill="none" filter="url(#wob)"{dash}/><path d="{d}" stroke="#1b2a30" stroke-width="4" fill="none"{dash}/>'
    # đường tắt đã mở
    v = anchor("village", "b"); cv = anchor("cave", "b")
    svg += f'<path d="M{v[0]},{v[1]} L{v[0]},420 L{cv[0]},420 L{cv[0]},{cv[1]}" stroke="{SEAL}" stroke-width="1.6" stroke-dasharray="6 4" fill="none" filter="url(#wob)"/>'
    for rid, (x, y) in WORLD_POS.items():
        if rid == "desert":
            continue
        svg += mask_cavity(f"m_{rid}", rid, x, y, s)
        svg += f'<g filter="url(#ink)"><rect x="{x}" y="{y}" width="{bw*s}" height="{bh*s}" fill="#1b2a30" mask="url(#m_{rid})"/></g>'
    svg += seal(WORLD_POS["village"][0] + 24, WORLD_POS["village"][1] + 52, size=14)
    svg += seal(WORLD_POS["cave"][0] + 50, WORLD_POS["cave"][1] + 60, size=14)
    svg += seal(WORLD_POS["cave"][0] + 150, WORLD_POS["cave"][1] + 15, "station", size=14)
    svg += seal(WORLD_POS["village"][0] + 140, WORLD_POS["village"][1] + 50, "station", size=14)
    fx, fy = WORLD_POS["forest"]
    svg += f'<g transform="translate({fx+120},{fy+44})"><circle r="6" fill="#0c1418" stroke="{BONE}" stroke-width="1.4"/><circle r="2.3" fill="{BONE}"/></g>'
    svg += "</svg>"
    html = hk_title("VƯƠNG QUỐC GIÓ", "Bản đồ chỉ gồm các khu đã mua bản phác và đã nghỉ ở đèn", y=22)
    for rid, (x, y) in WORLD_POS.items():
        if rid == "desert":
            continue
        html += (f'<div class="abs serif" style="left:{x}px;top:{y+bh*s+4}px;width:{bw*s}px;text-align:center;color:{BONE};font-size:12px;letter-spacing:2px">{REGIONS[rid]["name"].upper()}</div>')
    dx, dy = WORLD_POS["desert"]
    html += f'<div class="abs serif" style="left:{dx}px;top:{dy+25}px;width:{bw*s}px;text-align:center;color:#6d7774;font-size:12px;font-style:italic">vùng chưa có bản phác…</div>'
    html += f'<div class="abs serif" style="left:250px;top:428px;color:{SEAL};font-size:11px;font-style:italic">đường tắt Làng — Hang</div>'
    html += f'<div class="abs serif" style="left:790px;top:300px;width:150px;color:{BONE};font-size:12px;line-height:22px">' \
            f'<span style="color:{SEAL}">▣</span> Đèn nghỉ ×2<br><span style="color:{SEAL}">◉</span> Trạm ×2<br>◎ Bạn ở đây<br><span style="color:{SEAL}">┅</span> Đường tắt</div>'
    html += '<div class="abs sans" style="left:640px;top:508px;width:290px;text-align:right;color:#5f6b68;font-size:11px">Chọn vùng để phóng · Esc đóng</div>'
    return page(svg + html, bg="#0c1418")


def hud_b():
    b = f'<img class="abs" src="{BG}" style="left:0;top:0;width:960px;height:540px;image-rendering:pixelated">'
    b += '<div class="abs" style="left:0;top:0;width:960px;height:540px;background:radial-gradient(ellipse at 50% 55%, transparent 55%, rgba(5,10,12,.55) 100%)"></div>'
    svg = f'<svg class="abs" style="left:0;top:0" width="960" height="540">{HK_DEFS}'
    # bình khí
    svg += '<clipPath id="ves"><circle cx="58" cy="54" r="27"/></clipPath>'
    svg += f'<circle cx="58" cy="54" r="31" fill="#0c1418" stroke="{BONE}" stroke-width="2.4" filter="url(#wob)"/>'
    svg += '<g clip-path="url(#ves)"><rect x="25" y="62" width="70" height="30" fill="#bfe8d6"/><path d="M25,62 q9,-4 17,0 t17,0 t17,0 t17,0" fill="#e9fff3"/></g>'
    svg += f'<path d="M30,30 q-14,24 4,48" stroke="{BONE}" stroke-width="2" fill="none" filter="url(#wob)"/>'
    # lá máu
    for i in range(6):
        x = 104 + i * 23
        full = i < 4
        svg += f'<path d="M{x},52 q9,-16 0,-26 q-9,10 0,26z" transform="rotate(18 {x} 40)" fill="{BONE if full else "#0c1418"}" stroke="{BONE}" stroke-width="1.6" filter="url(#wob)"/>'
    # pip kỹ năng (nhỏ, chỉ báo hồi chiêu)
    for i, ready in enumerate([1, 0, 1, 1]):
        svg += f'<circle cx="{108+i*14}" cy="70" r="4" fill="{"#bfe8d6" if ready else "none"}" stroke="#bfe8d6" stroke-width="1.2"/>'
    svg += "</svg>"
    b += svg
    b += f'<div class="abs serif" style="left:172px;top:62px;color:{BONE};font-size:15px">◈ 248</div>'
    b += hk_title("RỪNG BỜ SUỐI", "", y=150).replace(f"color:{BONE};font-size:26px", f"color:{BONE};font-size:34px;text-shadow:0 2px 8px #000")
    b += '<div class="abs serif" style="left:0;top:242px;width:960px;text-align:center;color:#c9c0a8;font-size:13px;font-style:italic;text-shadow:0 1px 4px #000">tên vùng hiện 2 giây khi vừa bước vào, rồi mờ dần</div>'
    return page(b)


# ================================================================ C. KIỂU ORI (bản đồ sáng)
JADE = "#92e6be"
AMBER = "#ffc483"
ORI_CSS = """
.glass{background:linear-gradient(160deg,rgba(28,58,64,.62),rgba(12,26,34,.55));border:1px solid rgba(146,230,190,.28);border-radius:14px;backdrop-filter:blur(6px);box-shadow:0 8px 30px rgba(0,0,0,.35)}
.disp{font-family:'Noto Serif Display','Noto Serif',serif;font-weight:300;letter-spacing:3px}
"""
ORI_DEFS = f"""<defs>
<filter id="glow" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="3.5" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
<filter id="soft" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="9"/></filter>
<filter id="fog" x="-30%" y="-30%" width="160%" height="160%"><feGaussianBlur stdDeviation="16"/></filter>
<linearGradient id="earth" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4b8070"/><stop offset=".25" stop-color="#2c5149"/><stop offset="1" stop-color="#14262a"/></linearGradient>
<linearGradient id="water" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#5fb3c4" stop-opacity=".75"/><stop offset="1" stop-color="#1b3b4a" stop-opacity=".2"/></linearGradient>
</defs>"""


def ori_backdrop():
    return (f'<img class="abs" src="{BAMBOO}" style="left:-40px;top:-30px;width:1040px;height:600px;object-fit:cover;filter:blur(5px) brightness(.38) saturate(.9) hue-rotate(-8deg)">'
            '<div class="abs" style="inset:0;background:radial-gradient(ellipse at 40% 45%, rgba(40,90,90,.25), rgba(4,10,18,.75) 85%)"></div>')


def glow_icon(kind, cx, cy, color, r=11):
    return (f'<circle cx="{cx}" cy="{cy}" r="{r+6}" fill="{color}" opacity=".18" filter="url(#soft)"/>'
            f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="rgba(10,24,30,.85)" stroke="{color}" stroke-width="1.4" filter="url(#glow)"/>'
            + icon(kind, cx, cy, r * 1.15, color=color, stroke="#0b1a20"))


def ori_terrain(rid, ox, oy, s, glow=True):
    out = terrain_rects(rid, ox, oy, s, 'fill="url(#earth)"')
    if glow:
        lines = []
        for x, y, w, h in REGIONS[rid]["terrain"]:
            X, Y = tx(x, y, ox, oy, s)
            X0 = max(X, ox); X1 = min(X + w * s, ox + BOUNDS[2] * s)
            lines.append(f'<line x1="{X0:.1f}" y1="{Y:.1f}" x2="{X1:.1f}" y2="{Y:.1f}" stroke="{JADE}" stroke-width="1.6" stroke-linecap="round"/>')
        out += f'<g filter="url(#glow)" opacity=".9">{"".join(lines)}</g>'
    return out


def area_c():
    ox, oy, s = 40, 120, 650 / 1040
    svg = f'<svg class="abs" style="left:0;top:0" width="960" height="540">{ORI_DEFS}'
    wx, wy = tx(444, 500, ox, oy, s)
    svg += f'<rect x="{wx}" y="{wy}" width="{240*s}" height="{60*s}" fill="url(#water)"/>'
    svg += ori_terrain("forest", ox, oy, s)
    # tán cây / thân cây vẽ mềm
    tx0, ty0 = tx(195, 300, ox, oy, s)
    svg += f'<rect x="{tx0-3}" y="{ty0}" width="7" height="{130*s}" fill="#5b4a3a" opacity=".9"/><ellipse cx="{tx0+20}" cy="{ty0-8}" rx="46" ry="14" fill="#4f8a6c" opacity=".55" filter="url(#soft)"/>'
    # sương che phần chưa khám phá
    fx = tx(700, 0, ox, oy, s)[0]
    svg += f'<rect x="{fx+10}" y="70" width="460" height="420" fill="#0d1d26" opacity=".97" filter="url(#fog)"/>'
    for ex, ey, er in [(fx+40, 200, 60), (fx+90, 330, 80), (fx+20, 400, 50)]:
        svg += f'<ellipse cx="{ex}" cy="{ey}" rx="{er}" ry="{er*.55}" fill="#9fc7bb" opacity=".07" filter="url(#soft)"/>'
    for k, x, y, _ in FOREST_MARKERS:
        if x > 700:
            continue
        X, Y = tx(x, y, ox, oy, s)
        col = {"lantern": AMBER, "exit": "#cfe9df", "tree": "#d6c29a", "cache": AMBER, "trainer": "#c6a9e8"}[k]
        svg += glow_icon(k, X, Y - 20, col, 10)
    X, Y = tx(*PLAYER, ox, oy, s)
    svg += f'<circle cx="{X+12}" cy="{Y-10}" r="16" fill="none" stroke="{JADE}" stroke-width="1" opacity=".5"/><circle cx="{X+12}" cy="{Y-10}" r="6" fill="#e9fff5" filter="url(#glow)"/>'
    # tooltip neo vào đèn
    lx, ly = tx(398, 430, ox, oy, s)
    svg += f'<line x1="{lx}" y1="{ly-32}" x2="{lx}" y2="{ly-78}" stroke="{AMBER}" stroke-width="1" opacity=".6"/>'
    svg += "</svg>"
    html = ori_backdrop() + svg
    html += f'<div class="abs disp" style="left:40px;top:28px;color:#eaf6ef;font-size:30px">Rừng Bờ Suối</div>'
    html += f'<div class="abs" style="left:42px;top:72px;color:#9fc7bb;font-size:12px;letter-spacing:1px">MƯA · NƯỚC DÂNG THEO NHỊP</div>'
    html += (f'<div class="abs glass" style="left:{lx-90}px;top:{ly-150}px;width:200px;padding:9px 12px">'
             f'<div style="color:{AMBER};font-size:13px;font-weight:600">Đèn Bờ Suối</div>'
             f'<div style="color:#cfe3dc;font-size:11px;margin-top:2px">Checkpoint đang dùng · hồi máu khi nghỉ</div></div>')
    # bảng bên phải
    html += '<div class="abs glass" style="left:722px;top:28px;width:212px;height:420px;padding:16px 16px">'
    html += ('<svg width="64" height="64" style="float:left;margin-right:10px"><circle cx="32" cy="32" r="26" stroke="rgba(146,230,190,.2)" stroke-width="5" fill="none"/>'
             f'<circle cx="32" cy="32" r="26" stroke="{JADE}" stroke-width="5" fill="none" stroke-dasharray="{163*.64} 163" transform="rotate(-90 32 32)" stroke-linecap="round" style="filter:drop-shadow(0 0 4px {JADE})"/>'
             '<text x="32" y="37" text-anchor="middle" fill="#eaf6ef" font-size="15" font-family="Noto Sans">64%</text></svg>')
    html += '<div style="color:#eaf6ef;font-size:14px;padding-top:12px">Khám phá</div><div style="color:#9fc7bb;font-size:11px">còn 1 lối, 1 bí mật</div><div style="clear:both;height:14px"></div>'
    rows = [("Vật mẫu", "1/6"), ("Đèn nghỉ", "1/1"), ("Lối ra", "2/3"), ("Rương", "0/1")]
    for t, v in rows:
        html += f'<div style="display:flex;justify-content:space-between;color:#cfe3dc;font-size:12px;padding:5px 0;border-bottom:1px solid rgba(146,230,190,.12)"><span>{t}</span><span style="color:#eaf6ef">{v}</span></div>'
    html += '<div style="color:#9fc7bb;font-size:11px;letter-spacing:1px;margin:16px 0 6px">LỌC BIỂU TƯỢNG</div>'
    for t, c, on in [("Đèn nghỉ", AMBER, 1), ("Trạm", JADE, 1), ("Lối ra", "#cfe9df", 1), ("Nhiệm vụ", "#ffd36b", 1), ("Ghim", "#efadd0", 0)]:
        html += (f'<div style="display:flex;align-items:center;gap:8px;color:{"#eaf6ef" if on else "#6f8c86"};font-size:12px;padding:3px 0">'
                 f'<span style="width:10px;height:10px;border-radius:5px;background:{c if on else "transparent"};border:1px solid {c};box-shadow:0 0 6px {c if on else "transparent"}"></span>{t}</div>')
    html += "</div>"
    html += ('<div class="abs glass" style="left:40px;top:478px;width:200px;height:34px;border-radius:17px;display:flex;align-items:center;gap:10px;padding:0 14px;color:#cfe3dc;font-size:14px">'
             f'−<div style="flex:1;height:3px;background:rgba(146,230,190,.25);border-radius:2px;position:relative"><div style="position:absolute;left:55%;top:-4px;width:11px;height:11px;border-radius:6px;background:{JADE};box-shadow:0 0 8px {JADE}"></div></div>+</div>')
    html += '<div class="abs" style="left:260px;top:487px;color:#7fa39b;font-size:12px">Kéo để xem · Cuộn phóng quanh con trỏ · F về vị trí · Esc đóng</div>'
    return page(html, ORI_CSS, bg="#08141b")


def world_c():
    s = WORLD_SCALE
    bw, bh = BOUNDS[2], BOUNDS[3]
    svg = f'<svg class="abs" style="left:0;top:0" width="960" height="540">{ORI_DEFS}'
    for rid, (x, y) in WORLD_POS.items():
        col = REGIONS[rid]["color"]
        svg += f'<ellipse cx="{x+bw*s/2}" cy="{y+bh*s/2}" rx="{bw*s*.62}" ry="{bh*s*.75}" fill="{col}" opacity=".16" filter="url(#soft)"/>'
    for a, c in WORLD_LINKS:
        (ax, ay), (cx, cy) = WORLD_POS[a], WORLD_POS[c]
        svg += f'<line x1="{ax+bw*s/2}" y1="{ay+bh*s*.7}" x2="{cx+bw*s/2}" y2="{cy+bh*s*.7}" stroke="{JADE}" stroke-width="1.2" opacity=".35" stroke-dasharray="2 5"/>'
    for rid, (x, y) in WORLD_POS.items():
        svg += ori_terrain(rid, x, y, s)
    dx, dy = WORLD_POS["desert"]
    svg += f'<rect x="{dx-30}" y="{dy-30}" width="{bw*s+60}" height="{bh*s+60}" fill="#0b1a22" opacity=".97" filter="url(#fog)"/>'
    svg += glow_icon("station", WORLD_POS["village"][0] + 140, WORLD_POS["village"][1] + 40, JADE, 8)
    svg += glow_icon("station", WORLD_POS["cave"][0] + 150, WORLD_POS["cave"][1] + 8, JADE, 8)
    svg += glow_icon("lantern", WORLD_POS["village"][0] + 24, WORLD_POS["village"][1] + 44, AMBER, 7)
    svg += glow_icon("lantern", WORLD_POS["cave"][0] + 50, WORLD_POS["cave"][1] + 50, AMBER, 7)
    svg += glow_icon("quest", WORLD_POS["temple"][0] + 90, WORLD_POS["temple"][1] + 22, "#ffd36b", 7)
    fx, fy = WORLD_POS["forest"]
    svg += f'<circle cx="{fx+120}" cy="{fy+40}" r="14" fill="none" stroke="{JADE}" opacity=".5"/><circle cx="{fx+120}" cy="{fy+40}" r="5" fill="#e9fff5" filter="url(#glow)"/>'
    # vòng giữ để dịch chuyển ở trạm Hang
    cx, cy = WORLD_POS["cave"][0] + 150, WORLD_POS["cave"][1] + 8
    svg += f'<circle cx="{cx}" cy="{cy}" r="17" fill="none" stroke="#eafff4" stroke-width="2.2" stroke-dasharray="{107*.6} 107" transform="rotate(-90 {cx} {cy})" filter="url(#glow)"/>'
    svg += "</svg>"
    html = ori_backdrop() + svg
    html += '<div class="abs disp" style="left:40px;top:24px;color:#eaf6ef;font-size:30px">Vương Quốc Gió</div>'
    pct = {"village": 100, "forest": 64, "cave": 82, "temple": 40, "snow": 18}
    for rid, (x, y) in WORLD_POS.items():
        col = REGIONS[rid]["color"]
        name = REGIONS[rid]["name"] if rid != "desert" else "???"
        sub = f"{pct[rid]}%" if rid in pct else "chưa khám phá"
        html += (f'<div class="abs" style="left:{x}px;top:{y+bh*s+4}px;width:{bw*s}px;text-align:center;text-shadow:0 0 8px #000">'
                 f'<span class="disp" style="color:{col};font-size:14px;letter-spacing:2px">{name}</span> '
                 f'<span style="color:#9fc7bb;font-size:11px">{sub}</span></div>')
    html += (f'<div class="abs glass" style="left:{cx+26}px;top:{cy-60}px;width:190px;padding:9px 12px">'
             f'<div style="color:{JADE};font-size:13px;font-weight:600">Trạm Hang Rễ Cổ</div>'
             f'<div style="color:#cfe3dc;font-size:11px;margin-top:2px">Giữ <b>E</b> để dịch chuyển · 0,6 s</div></div>')
    html += '<div class="abs glass" style="left:780px;top:300px;width:154px;padding:12px 14px;font-size:12px;color:#cfe3dc;line-height:22px">'
    for t, c in [("Trạm ×2", JADE), ("Đèn nghỉ ×2", AMBER), ("Nhiệm vụ ×1", "#ffd36b"), ("Bạn ở đây", "#e9fff5")]:
        html += f'<div><span style="display:inline-block;width:9px;height:9px;border-radius:5px;background:{c};box-shadow:0 0 6px {c};margin-right:8px"></span>{t}</div>'
    html += '</div><div class="abs" style="left:40px;top:500px;color:#7fa39b;font-size:12px">Chọn vùng để phóng vào · Giữ E ở trạm để dịch chuyển · Esc đóng</div>'
    return page(html, ORI_CSS, bg="#08141b")


def hud_c():
    b = f'<img class="abs" src="{BG}" style="left:0;top:0;width:960px;height:540px;image-rendering:pixelated">'
    b += '<div class="abs" style="inset:0;background:linear-gradient(to top, rgba(4,12,18,.55), transparent 22%)"></div>'
    svg = f'<svg class="abs" style="left:0;top:0" width="960" height="540">{ORI_DEFS}'
    for i in range(6):
        x = 40 + i * 24
        full = i < 4
        svg += f'<circle cx="{x}" cy="486" r="8.5" fill="{"#ed947c" if full else "rgba(20,30,34,.7)"}" stroke="#ffd2c4" stroke-width="1.2" {"filter=url(#glow)" if full else ""} opacity="{1 if full else .7}"/>'
    for i in range(5):
        x = 40 + i * 22
        full = i < 3
        svg += f'<rect x="{x-6}" y="{504}" width="12" height="12" rx="3" transform="rotate(45 {x} 510)" fill="{"#8acbdf" if full else "rgba(20,30,34,.7)"}" stroke="#d2f1fb" stroke-width="1" {"filter=url(#glow)" if full else ""}/>'
    # 3 kỹ năng tròn góc phải dưới (+1 slot khóa)
    for i, (k, c, g, cd) in enumerate([("K", JADE, "≋", 0), ("U", AMBER, "◎", .45), ("I", "#a9deb0", "✚", 0)]):
        cx = 818 + i * 50
        svg += f'<circle cx="{cx}" cy="494" r="19" fill="rgba(10,24,30,.78)" stroke="{c}" stroke-width="1.6" {"filter=url(#glow)" if not cd else ""}/>'
        if cd:
            svg += f'<circle cx="{cx}" cy="494" r="19" fill="none" stroke="#eaf6ef" stroke-width="2.5" stroke-dasharray="{119*(1-cd)} 119" transform="rotate(-90 {cx} 494)"/>'
        svg += f'<text x="{cx}" y="501" text-anchor="middle" fill="{c}" font-size="18" font-family="Noto Sans">{g}</text>'
        svg += f'<text x="{cx}" y="526" text-anchor="middle" fill="#cfe3dc" font-size="11" font-family="Noto Sans">{k}</text>'
    svg += "</svg>"
    b += svg
    b += f'<div class="abs" style="left:190px;top:478px;color:{AMBER};font-size:14px;text-shadow:0 0 8px rgba(255,196,131,.8)">✦ 248</div>'
    b += '<div class="abs" style="left:290px;top:300px;color:#fff1d9;font-size:13px;text-shadow:0 0 6px #000">+12 xu</div>'
    b += (f'<div class="abs glass" style="left:330px;top:24px;width:300px;padding:8px 14px;text-align:center;opacity:.92">'
          f'<div style="color:#ffd36b;font-size:11px;letter-spacing:2px">NHIỆM VỤ MỚI</div><div style="color:#eaf6ef;font-size:14px">Hạ Nấm Lùn để mở đường</div></div>')
    b += '<div class="abs" style="left:330px;top:84px;width:300px;text-align:center;color:#cfe3dc;font-size:11px;text-shadow:0 0 5px #000">thẻ hiện 3 giây khi nhận nhiệm vụ, HUD mờ đi khi đứng yên</div>'
    return page(b, ORI_CSS)


# ================================================================ ĐỀ XUẤT: Rừng Bờ Suối 8 phòng
# Đơn vị lưới = 1 màn hình 960×540. (cột, hàng, rộng, cao, tên, ghi chú)
ROOMS = {
    "R1": (0, 1, 1, 1, "Cửa Rừng", "an toàn · tập đánh Nấm Lùn"),
    "R2": (1, 1, 2, 1, "Bậc Đá Rêu", "2 bậc đá · Nấm Lùn"),
    "R3": (2, 0, 1, 1, "Tán Cây Cổ", "nhánh phụ · rương"),
    "R4": (3, 1, 1, 1, "Đèn Bờ Suối", "checkpoint"),
    "R5": (3, 2, 1, 1, "Hốc Bọ", "Bọ Vỏ Cây · Lướt Gió"),
    "R6": (4, 1, 2, 1, "Vực Lướt Gió", "vực cần lướt · bọ canh cổng"),
    "R7": (4, 2, 2, 1, "Bậc Suối Ngập", "nước dâng theo nhịp"),
    "R8": (3, 0, 3, 1, "Cầu Rễ", "đường về · mở lối tắt"),
}
# (x, y lưới, loại, nhãn) — loại: door, climb, drop, shortcut, secret, exit
LINKS_PLAN = [
    (0, 1.72, "exit", "← Làng Đồi Gió"), (1, 1.72, "door", ""), (2.5, 1, "climb", "leo cây"),
    (3, 1.72, "door", ""), (3.5, 2, "climb", "dây leo"), (4, 1.72, "door", ""),
    (4.55, 2, "drop", "rơi"), (5.6, 2, "climb", "dây thừng"), (4, 2.6, "door", ""),
    (5, 3, "exit", "↓ Đền Trăng"), (6, 1.72, "exit", "Hang Rễ Cổ →"), (5.6, 1, "climb", "rễ nâng"),
    (3.5, 1, "shortcut", "cửa sập 1 chiều"), (3, 0.5, "secret", "vách vỡ"),
]
ROUTE = [("R1", 1), ("R2", 2), ("R4", 3), ("R5", 4), ("R4", None), ("R6", 5), ("R8", 6)]
PLAN_U = (128, 86)
PLAN_O = (112, 104)


def _gp(gx, gy, o=PLAN_O, u=PLAN_U):
    return o[0] + gx * u[0], o[1] + gy * u[1]


def link_glyph(kind, x, y, color_door="#e5eedf"):
    if kind == "door":
        return f'<rect x="{x-4}" y="{y-9}" width="8" height="18" fill="#101c24" stroke="{color_door}" stroke-width="1.5"/>'
    if kind == "climb":
        return f'<g stroke="#d6c29a" stroke-width="1.6"><line x1="{x-4}" y1="{y-10}" x2="{x-4}" y2="{y+10}"/><line x1="{x+4}" y1="{y-10}" x2="{x+4}" y2="{y+10}"/>' + "".join(f'<line x1="{x-4}" y1="{y-6+k*6}" x2="{x+4}" y2="{y-6+k*6}"/>' for k in range(3)) + "</g>"
    if kind == "drop":
        return f'<path d="M{x},{y-10} L{x},{y+8} M{x-5},{y+3} L{x},{y+9} L{x+5},{y+3}" stroke="#8acbdf" stroke-width="2" fill="none"/>'
    if kind == "shortcut":
        return f'<path d="M{x},{y-10} L{x},{y+8} M{x-5},{y+3} L{x},{y+9} L{x+5},{y+3}" stroke="{AMBER}" stroke-width="2.4" fill="none"/><circle cx="{x}" cy="{y-12}" r="3" fill="{AMBER}"/>'
    if kind == "secret":
        return f'<path d="M{x-2},{y-10} L{x+3},{y-3} L{x-3},{y+3} L{x+2},{y+10}" stroke="#efadd0" stroke-width="2" fill="none" stroke-dasharray="3 2"/>'
    if kind == "exit":
        return f'<circle cx="{x}" cy="{y}" r="7" fill="#101c24" stroke="{JADE}" stroke-width="2"/>'
    return ""


def forest_plan():
    ux, uy = PLAN_U
    svg = '<svg class="abs" style="left:0;top:0" width="960" height="540"><rect width="960" height="540" fill="#101c24"/>'
    for i in range(7):
        x = _gp(i, 0)[0]
        svg += f'<line x1="{x}" y1="{PLAN_O[1]}" x2="{x}" y2="{PLAN_O[1]+3*uy}" stroke="#1d3038" stroke-dasharray="2 4"/>'
    for j in range(4):
        y = _gp(0, j)[1]
        svg += f'<line x1="{PLAN_O[0]}" y1="{y}" x2="{PLAN_O[0]+6*ux}" y2="{y}" stroke="#1d3038" stroke-dasharray="2 4"/>'
    colors = {"R1": "#2c4640", "R2": "#2c4640", "R3": "#3a3f2e", "R4": "#4a3f2c", "R5": "#2e3b4a",
              "R6": "#2c4640", "R7": "#24404c", "R8": "#3a3346"}
    html = ""
    for rid, (gx, gy, w, h, name, note) in ROOMS.items():
        x, y = _gp(gx, gy)
        svg += f'<rect x="{x+3}" y="{y+3}" width="{w*ux-6}" height="{h*uy-6}" rx="4" fill="{colors[rid]}" stroke="#7d9e9c" stroke-width="1.2"/>'
        html += (f'<div class="abs" style="left:{x+10}px;top:{y+8}px;width:{w*ux-20}px;color:#e5eedf;font-size:13px;font-weight:600">{rid} · {name}</div>'
                 f'<div class="abs" style="left:{x+10}px;top:{y+27}px;width:{w*ux-20}px;color:#b8cbc6;font-size:11px;line-height:14px">{note}</div>')
    # tuyến lần đầu
    pts = []
    for rid, _ in ROUTE:
        gx, gy, w, h, *_ = ROOMS[rid]
        pts.append(_gp(gx + w / 2 + (0.18 if w == 1 else 0), gy + h * .8))
    pts[4] = (pts[4][0] + 14, pts[4][1])
    d = "M" + " L".join(f"{x:.0f},{y:.0f}" for x, y in pts)
    svg += f'<path d="{d}" stroke="{AMBER}" stroke-width="2" fill="none" opacity=".55" stroke-dasharray="6 4"/>'
    for (rid, n), (x, y) in zip(ROUTE, pts):
        if n:
            svg += f'<circle cx="{x}" cy="{y}" r="9" fill="{AMBER}"/><text x="{x}" y="{y+4}" text-anchor="middle" font-size="11" font-family="Noto Sans" font-weight="700" fill="#101c24">{n}</text>'
    for gx, gy, kind, label in LINKS_PLAN:
        x, y = _gp(gx, gy)
        svg += link_glyph(kind, x, y)
        if label:
            off = {"exit": (12, -8), "climb": (8, -16), "drop": (8, -4), "shortcut": (8, -20), "secret": (-46, 12)}[kind]
            if label.startswith("←"):
                off = (-100, -26)
            elif label.endswith("→"):
                off = (-58, -30)
            html += f'<div class="abs" style="left:{x+off[0]}px;top:{y+off[1]}px;color:#9fb5b3;font-size:10.5px;white-space:nowrap">{label}</div>'
    svg += "</svg>"
    html = svg + html
    html += '<div class="abs" style="left:60px;top:22px;color:#e5eedf;font-size:24px">Rừng Bờ Suối mở rộng · đề xuất 8 phòng</div>'
    html += '<div class="abs" style="left:60px;top:56px;color:#9fb5b3;font-size:13px">Mỗi ô lưới = 1 màn 960×540 · khung 6 × 3 màn · 13 màn tổng · 3 lối ra vùng · 2 vòng lặp · 1 lối tắt về đèn</div>'
    leg = [("door", "Cửa hai chiều"), ("climb", "Leo"), ("drop", "Rơi một chiều"), ("shortcut", "Lối tắt (mở từ phía trong)"),
           ("secret", "Bí mật"), ("exit", "Lối sang vùng khác")]
    svg2 = '<svg class="abs" style="left:0;top:0" width="960" height="540">'
    lx = 60
    for k, t in leg:
        svg2 += link_glyph(k, lx + 8, 397)
        html += f'<div class="abs" style="left:{lx+22}px;top:389px;color:#cfe3dc;font-size:12px;white-space:nowrap">{t}</div>'
        lx += 24 + len(t) * 6.6 + 20
    svg2 += f'<circle cx="68" cy="430" r="9" fill="{AMBER}"/><text x="68" y="434" text-anchor="middle" font-size="11" font-family="Noto Sans" font-weight="700" fill="#101c24">1</text></svg>'
    html += svg2
    html += '<div class="abs" style="left:84px;top:422px;color:#cfe3dc;font-size:12px">Tuyến lần đầu: Cửa Rừng → Bậc Đá → Đèn → xuống Hốc Bọ lấy Lướt Gió → về Đèn → vượt Vực → lên Cầu Rễ → cửa sập rơi về Đèn (mở lối tắt).</div>'
    html += ('<div class="abs" style="left:60px;top:450px;width:840px;color:#9fb5b3;font-size:12px;line-height:19px">'
             'Vòng 1: Đèn → Vực → Cầu Rễ → cửa sập → Đèn. Vòng 2: Vực ↓ rơi → Bậc Suối Ngập → dây thừng → Vực (rơi không chết, có đường về). '
             'Nước dâng ở R7 đổi lựa chọn: chờ nước rút để đi bậc thấp sang Đền Trăng, hoặc leo dây về Vực. '
             'Nhánh phụ R3 có rương; vách vỡ R3↔R8 chỉ phá được từ phía Cầu Rễ.</div>')
    return page(html)


def forest_plan_map():
    """Bản đồ khu lai B + C cho 8 phòng: nét mực, sương mềm, icon phát sáng."""
    o, u = (70, 130), (118, 66)
    svg = f'<svg class="abs" style="left:0;top:0" width="960" height="540">{HK_DEFS}{ORI_DEFS}{hk_backdrop()}'
    explored = {"R1", "R2", "R3", "R4", "R5", "R6"}
    for rid, (gx, gy, w, h, *_rest) in ROOMS.items():
        x, y = _gp(gx, gy, o, u)
        if rid in explored:
            svg += f'<g filter="url(#ink)"><rect x="{x+4}" y="{y+4}" width="{w*u[0]-8}" height="{h*u[1]-8}" fill="#1b2a30"/></g>'
            # vài bậc gợi ý bên trong
            svg += f'<g stroke="{BONE}" stroke-width="1.6" opacity=".75" filter="url(#wob)"><line x1="{x+18}" y1="{y+h*u[1]-22}" x2="{x+w*u[0]*.45}" y2="{y+h*u[1]-22}"/><line x1="{x+w*u[0]*.55}" y1="{y+h*u[1]*.55}" x2="{x+w*u[0]-20}" y2="{y+h*u[1]*.55}"/></g>'
        else:
            svg += f'<rect x="{x+4}" y="{y+4}" width="{w*u[0]-8}" height="{h*u[1]-8}" fill="none" stroke="{BONE}" stroke-width="1" stroke-dasharray="3 5" opacity=".35"/>'
    # sương mềm phủ phòng chưa đi
    for rid in ("R7", "R8"):
        gx, gy, w, h, *_ = ROOMS[rid]
        x, y = _gp(gx, gy, o, u)
        svg += f'<rect x="{x-6}" y="{y-6}" width="{w*u[0]+12}" height="{h*u[1]+12}" fill="#0c1418" opacity=".72" filter="url(#fog)"/>'
    for gx, gy, kind, _ in LINKS_PLAN:
        x, y = _gp(gx, gy, o, u)
        if kind == "door":
            svg += f'<rect x="{x-3}" y="{y-8}" width="6" height="16" fill="#0c1418"/>'
        elif kind == "exit" and gy != 3:  # lối Đền Trăng nằm trong R7 chưa đi
            svg += glow_icon("exit", x, y, "#cfe9df", 9)
    for rid, kind, col in [("R4", "lantern", AMBER), ("R3", "cache", AMBER), ("R5", "trainer", "#c6a9e8")]:
        gx, gy, w, h, *_ = ROOMS[rid]
        x, y = _gp(gx + w / 2, gy + h / 2, o, u)
        svg += glow_icon(kind, x, y, col, 10)
    x, y = _gp(4.75, 1.55, o, u)
    svg += f'<circle cx="{x}" cy="{y}" r="15" fill="none" stroke="{JADE}" opacity=".5"/><circle cx="{x}" cy="{y}" r="5.5" fill="#e9fff5" filter="url(#glow)"/>'
    x, y = _gp(2.3, 1.5, o, u)
    svg += f'<g filter="url(#wob)" stroke="{SEAL}" stroke-width="2.2"><line x1="{x-6}" y1="{y-6}" x2="{x+6}" y2="{y+6}"/><line x1="{x+6}" y1="{y-6}" x2="{x-6}" y2="{y+6}"/></g>'
    svg += "</svg>"
    html = svg + hk_title("RỪNG BỜ SUỐI", "Hướng lai B + C · khung mực, sương mềm, icon phát sáng", y=26)
    for rid, (gx, gy, w, h, name, _) in ROOMS.items():
        if rid in ("R7", "R8"):
            continue
        x, y = _gp(gx, gy, o, u)
        html += f'<div class="abs serif" style="left:{x+10}px;top:{y+8}px;color:#a59c87;font-size:10.5px;letter-spacing:1px">{name.upper()}</div>'
    html += ('<div class="abs glass" style="left:800px;top:140px;width:140px;padding:12px;font-size:12px;color:#cfe3dc;line-height:21px">'
             f'<div style="color:#eaf6ef;font-size:14px">Khám phá 62%</div>'
             '<div>Phòng 6/8</div><div>Đèn nghỉ 1/1</div><div>Lối ra 1/3</div><div>Rương 0/1</div></div>')
    html += '<div class="abs" style="left:70px;top:500px;color:#7f8a86;font-size:12px">Giữ E trên đèn/trạm: dịch chuyển · Chuột phải: ghim · Cuộn: phóng quanh con trỏ · Esc đóng</div>'
    return page(html, ORI_CSS, bg="#0c1418")


# ---------------------------------------------------------------- render
SHOTS = {
    "a-hud": hud_a, "a-area": area_a, "a-world": world_a,
    "b-hud": hud_b, "b-area": area_b, "b-world": world_b,
    "c-hud": hud_c, "c-area": area_c, "c-world": world_c,
    "rung-8-phong-so-do": forest_plan, "rung-8-phong-ban-do": forest_plan_map,
}


def render():
    prep_backgrounds()
    for name, fn in SHOTS.items():
        html = os.path.join(TMP, name + ".html")
        with open(html, "w", encoding="utf-8") as f:
            f.write(fn())
        png = os.path.join(OUT, name + ".png")
        subprocess.run(["google-chrome", "--headless=new", "--disable-gpu", "--hide-scrollbars",
                        "--allow-file-access-from-files", "--force-device-scale-factor=1",
                        "--window-size=960,540", f"--screenshot={png}", "file://" + html],
                       check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        print("ok", png)
    contact_sheet()


def contact_sheet():
    cols = [("A · Hiện tại", "a"), ("B · Kiểu Hollow Knight (bản đồ mực)", "b"), ("C · Kiểu Ori (bản đồ sáng)", "c")]
    rows = [("HUD trong màn", "hud"), ("Bản đồ khu", "area"), ("Bản đồ thế giới", "world")]
    W, H, pad, top, left = 480, 270, 12, 44, 120
    sheet = Image.new("RGB", (left + 3 * (W + pad) + pad, top + 3 * (H + pad) + pad), "#0b1216")
    d = ImageDraw.Draw(sheet)
    try:
        font = ImageFont.truetype("/usr/share/fonts/truetype/noto/NotoSans-Regular.ttf", 18)
    except OSError:
        font = ImageFont.load_default()
    for c, (label, key) in enumerate(cols):
        d.text((left + pad + c * (W + pad), 12), label, fill="#e5eedf", font=font)
        for r, (rlabel, rkey) in enumerate(rows):
            im = Image.open(os.path.join(OUT, f"{key}-{rkey}.png")).convert("RGB").resize((W, H), Image.LANCZOS)
            sheet.paste(im, (left + pad + c * (W + pad), top + r * (H + pad)))
    for r, (rlabel, _) in enumerate(rows):
        d.text((12, top + r * (H + pad) + H // 2 - 10), rlabel, fill="#9fb5b3", font=font)
    sheet.save(os.path.join(OUT, "so-sanh.png"))
    print("ok so-sanh.png")


if __name__ == "__main__":
    render()
