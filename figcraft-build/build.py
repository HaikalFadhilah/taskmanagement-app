"""Build FlowTask (from the Stitch project) as an editable FigCraft file.

Run:  python build.py   -> writes build.json, then figcraft-cli run it.
"""
import sys
from fc import Script, COLORS, V, SHADOW_CARD, SHADOW_SOFT, SHADOW_FAB, GRAD

s = Script()
W = 390          # mobile frame width (Stitch screenshots are 780 px @2x)
PAD = 20
INNER = W - 2 * PAD

# ============================================================ foundations
from fc import ROOT
s.add("text.loadFont", {"path": str(ROOT / "stitch" / "fonts" / "PlusJakartaSans[wght].ttf")})
s.add("page.rename", {"name": "Screens"})
s.add("variable.createCollection", {"name": "Theme", "modes": ["Light"]}, as_="theme")
for name, hexv in COLORS.items():
    s.add("variable.create", {"collection": s.ref("theme"), "name": name, "type": "color", "value": hexv})

pg_comp = s.add("page.add", {"name": "Components"})
s.add("page.select", {"index": 1})
s.add("page.setBackground", {"color": "#F4F2FA"})

CX = 0       # running x on the components page
def col(width):
    global CX
    x = CX
    CX += width + 80
    return x


# ------------------------------------------------------------ Status bar
sb = s.frame(None, "Status Bar", as_="c_status", x=col(W), y=0, width=W, height=44,
             layout="horizontal", padding=[0, 24, 0, 28], mainAlign="spaceBetween", crossAlign="center")
s.text(sb, "9:41", 15, 700)
right = s.frame(sb, "Indicators", layout="horizontal", gap=6, crossAlign="center", sizingH="hug", sizingV="hug")
s.icon(right, "signal_cellular_4_bar", 18)
s.icon(right, "wifi", 18)
s.icon(right, "battery_full", 18)
s.component("c_status")

# ------------------------------------------------------------ Chip
chip = s.frame(None, "Chip", as_="c_chip", x=col(120), y=0, layout="horizontal", padding=[4, 12, 4, 12],
               sizingH="hug", sizingV="hug", fill=V("Lavender"), cornerRadius=999)
s.text(chip, "FlowTask", 13, 700, "Primary", name="Label", as_="chip_label")
s.component("c_chip")
s.text_prop("c_chip", "Label", "chip_label")

# ------------------------------------------------------------ Avatar stack
def avatar_stack(parent, extra="+3", as_prefix=""):
    st = s.frame(parent, "Avatar Stack", layout="horizontal", gap=-10, sizingH="hug", sizingV="hug", crossAlign="center")
    for i in (1, 2):
        e = s.node("ellipse", st, f"Avatar {i}", {"fill": V("Lavender Strong"), "stroke": "#FFFFFF", "strokeWeight": 2,
                                                   "strokeAlign": "outside"}, width=28, height=28)
        s.image(s.ref(e), f"home-0{2 + i}.jpg")
    more = s.frame(st, "More", width=28, height=28, layout="horizontal", mainAlign="center", crossAlign="center",
                   fill=V("Surface"), cornerRadius=999, stroke="#FFFFFF", strokeWeight=2, strokeAlign="outside",
                   effects=[SHADOW_SOFT])
    s.text(more, extra, 11, 700, "Primary", name="Extra", as_=f"{as_prefix}extra")
    return st

# ------------------------------------------------------------ On Going card (variants Tone)
CARD_W = (INNER - 14) // 2           # 168
CARD_INNER = CARD_W - 32
cards = {}
for tone, bg in (("White", "Surface"), ("Lavender", "Lavender")):
    p = f"og_{tone}_"
    c = s.frame(None, f"Tone={tone}", as_=f"c_og_{tone}", x=CX, y=0 if tone == "White" else 220,
                width=CARD_W, layout="vertical", padding=16, gap=12, sizingV="hug",
                fill=V(bg), cornerRadius=24, effects=[SHADOW_CARD] if tone == "White" else [])
    s.text(c, "Mobile App Design", 14, 700, name="Title", as_=p + "title", sizingH="fill", textAutoResize="height",
           letterSpacing="-1%")
    pr = s.frame(c, "Progress", layout="vertical", gap=8, sizingH="fill", sizingV="hug")
    row = s.frame(pr, "Progress Label", layout="horizontal", mainAlign="spaceBetween", sizingH="fill", sizingV="hug")
    s.text(row, "Progress", 12, 600, "Text Muted")
    s.text(row, "10%", 12, 700, "Primary", name="Percent", as_=p + "pct")
    track = s.frame(pr, "Track", width=CARD_INNER, height=8, fill="#FFFFFF" if tone == "Lavender" else V("Lavender"),
                    cornerRadius=999, sizingH="fill", clip=True)
    s.node("rectangle", track, "Bar", {"fills": [GRAD], "cornerRadius": 999}, width=round(CARD_INNER * 0.1), height=8)
    team = s.frame(c, "Team", layout="horizontal", mainAlign="spaceBetween", crossAlign="center", sizingH="fill", sizingV="hug")
    s.text(team, "Team", 12, 600, "Text Muted")
    avatar_stack(team, "+3", p)
    due = s.frame(c, "Due", layout="horizontal", gap=6, crossAlign="center", sizingH="fill", sizingV="hug")
    s.icon(due, "calendar_today", 16, "Text Muted")
    s.text(due, "Oct 24, 10:00", 12, 700, name="Due", as_=p + "due")
    s.component(f"c_og_{tone}")
CX += CARD_W + 80
s.add("component.combineVariants", {"ids": [s.ref("c_og_White"), s.ref("c_og_Lavender")]}, as_="c_og")
s.set("c_og", name="Ongoing Card")
for prop, key in (("Title", "title"), ("Percent", "pct"), ("Due", "due"), ("Extra", "extra")):
    s.add("component.addProperty", {"id": s.ref("c_og"), "name": prop, "type": "text", "layer": s.ref(f"og_White_{key}")})
    s.add("component.bindProperty", {"layer": s.ref(f"og_Lavender_{key}"), "property": prop})

# ------------------------------------------------------------ Today task row (variants Done)
for done in ("false", "true"):
    p = f"td_{done}_"
    r = s.frame(None, f"Done={done}", as_=f"c_td_{done}", x=CX, y=0 if done == "false" else 120, width=INNER,
                layout="horizontal", padding=[16, 16, 16, 20], gap=12, crossAlign="center", sizingV="hug",
                fill=V("Surface"), cornerRadius=22, effects=[SHADOW_CARD])
    info = s.frame(r, "Info", layout="vertical", gap=8, sizingH="fill", sizingV="hug")
    t = s.text(info, "Client Wireframe Review", 15, 700, "Text Subtle" if done == "true" else "Text",
               name="Title", as_=p + "title", sizingH="fill", textAutoResize="height",
               textDecoration="strikethrough" if done == "true" else "none")
    meta = s.frame(info, "Meta", layout="horizontal", gap=10, crossAlign="center", sizingH="hug", sizingV="hug")
    s.icon(meta, "schedule", 18, "Primary")
    s.text(meta, "10.00 - 11.00", 14, 500, "Text Muted", name="Time", as_=p + "time")
    s.instance("c_chip", meta, as_=p + "chip")
    if done == "true":
        chk = s.frame(r, "Check", width=26, height=26, fill=V("Success"), cornerRadius=999,
                      layout="horizontal", mainAlign="center", crossAlign="center")
        s.icon(chk, "check", 18, "#FFFFFF")
    else:
        s.frame(r, "Check", width=26, height=26, fill=V("Lavender"), cornerRadius=999, stroke=V("Lavender Strong"),
                strokeWeight=1.5)
    s.component(f"c_td_{done}")
CX += INNER + 80
s.add("component.combineVariants", {"ids": [s.ref("c_td_false"), s.ref("c_td_true")]}, as_="c_td")
s.set("c_td", name="Today Task Row")
for prop, key in (("Title", "title"), ("Time", "time")):
    s.add("component.addProperty", {"id": s.ref("c_td"), "name": prop, "type": "text", "layer": s.ref(f"td_false_{key}")})
    s.add("component.bindProperty", {"layer": s.ref(f"td_true_{key}"), "property": prop})

# ------------------------------------------------------------ Bottom nav (variants Active)
TABS = [("Home", "home"), ("Calendar", "calendar_today"), ("Tasks", "content_paste"), ("Profile", "person")]
nav_ids = []
for k, (active, _) in enumerate(TABS):
    n = s.frame(None, f"Active={active}", as_=f"c_nav_{active}", x=CX, y=k * 120, width=W, height=84,
                layout="horizontal", padding=[12, 16, 20, 16], mainAlign="spaceAround", crossAlign="center",
                fill=V("Surface"), cornerRadius=[28, 28, 0, 0],
                effects=[{"type": "dropShadow", "color": "#1A1A290D", "offset": [0, -4], "radius": 20}])
    for label, ic in TABS:
        on = label == active
        it = s.frame(n, label, layout="vertical", gap=4, crossAlign="center", sizingH="hug", sizingV="hug",
                     padding=[0, 8, 0, 8])
        s.icon(it, ic, 24, "Primary" if on else "Text Subtle")
        s.text(it, label, 12, 700 if on else 600, "Primary" if on else "Text Subtle")
        if on:
            s.frame(it, "Indicator", width=20, height=3, fill=V("Primary"), cornerRadius=999)
    s.component(f"c_nav_{active}")
    nav_ids.append(s.ref(f"c_nav_{active}"))
CX += W + 80
s.add("component.combineVariants", {"ids": nav_ids}, as_="c_nav")
s.set("c_nav", name="Bottom Nav")

# ------------------------------------------------------------ FAB
fab = s.frame(None, "FAB", as_="c_fab", x=CX, y=0, width=58, height=58, layout="horizontal", mainAlign="center",
              crossAlign="center", fills=[GRAD], cornerRadius=999, effects=[SHADOW_FAB])
s.icon(fab, "add", 30, "#FFFFFF")
s.component("c_fab")
CX += 140

# ============================================================ screens (see screens.py)
import screens
screens.build(s, CX)

# ============================================================ Icons page
import os
from fc import ICONS
s.add("page.add", {"name": "Icons"})
s.add("page.select", {"index": 2})
s.add("page.setBackground", {"color": "#FFFFFF"})
names = sorted(f[:-4] for f in os.listdir(ICONS) if f.endswith(".svg") and not f.startswith("brand_"))
for k, name in enumerate(names):
    cell = s.frame(None, f"Icon/{name}", as_=f"ico_{name}", x=(k % 8) * 120, y=(k // 8) * 96, width=24, height=24)
    s.node("vector", f"ico_{name}", name, {"fill": V("Text"), "stroke": "none"}, path=__import__("fc").icon_path(name))
    s.component(f"ico_{name}")
    s.text(None, name, 10, 500, "Text Subtle", x=(k % 8) * 120, y=(k // 8) * 96 + 32)
s.add("page.select", {"index": 0})

out = sys.argv[1] if len(sys.argv) > 1 else "build.json"
print(s.dump(out), "steps ->", out)
