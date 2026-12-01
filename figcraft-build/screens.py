"""The nine FlowTask screens (rebuilt from the Stitch project, with its bugs fixed)."""
import re
from fc import V, COLORS, ROOT, ICONS, SHADOW_CARD, SHADOW_SOFT, SHADOW_FAB, GRAD, _fmt

W, PAD = 390, 20
INNER = W - 2 * PAD
GAP_X = 80
GRAD_V = {"type": "linearGradient", "stops": ["#6C63E0", "#4B45B2"], "from": [0.5, 0], "to": [0.5, 1]}
STAR = "M12 2 C12.8 8.5 15.5 11.2 22 12 C15.5 12.8 12.8 15.5 12 22 C11.2 15.5 8.5 12.8 2 12 C8.5 11.2 11.2 8.5 12 2 Z"
s = None  # set in build()


def brand_path(name, size):
    d = re.search(r' d="([^"]+)"', (ICONS / f"brand_{name}.svg").read_text(encoding="utf-8")).group(1)
    k = size / 24.0
    return re.sub(r"-?\d*\.?\d+", lambda m: _fmt(float(m.group()) * k), d)


# ---------------------------------------------------------------- helpers
def avatar(parent, img, size=28, ring=True, name="Avatar"):
    props = {"fill": V("Lavender Strong")}
    if ring:
        props.update(stroke="#FFFFFF", strokeWeight=2, strokeAlign="outside")
    e = s.node("ellipse", parent, name, props, width=size, height=size)
    s.image(s.ref(e), img)
    return e


def avatars(parent, imgs, size=28, extra=None, overlap=10):
    st = s.frame(parent, "Avatars", layout="horizontal", gap=-overlap, crossAlign="center", sizingH="hug", sizingV="hug")
    for i, img in enumerate(imgs):
        avatar(st, img, size, name=f"Avatar {i + 1}")
    if extra:
        m = s.frame(st, "More", width=size, height=size, layout="horizontal", mainAlign="center", crossAlign="center",
                    fill=V("Lavender"), cornerRadius=999, stroke="#FFFFFF", strokeWeight=2, strokeAlign="outside")
        s.text(m, extra, 11 if size < 36 else 13, 700, "Primary")
    return st


def row(parent, name="Row", gap=8, main="min", cross="center", grow=True, **kw):
    kw.setdefault("sizingH", "fill" if grow else "hug")
    kw.setdefault("sizingV", "hug")
    return s.frame(parent, name, layout="horizontal", gap=gap, mainAlign=main, crossAlign=cross, **kw)


def col(parent, name="Col", gap=8, grow=True, cross="min", **kw):
    kw.setdefault("sizingH", "fill" if grow else "hug")
    kw.setdefault("sizingV", "hug")
    return s.frame(parent, name, layout="vertical", gap=gap, crossAlign=cross, **kw)


def card(parent, name="Card", pad=20, gap=14, bg="Surface", radius=24, shadow=True, **kw):
    return s.frame(parent, name, layout="vertical", padding=pad, gap=gap, sizingH="fill", sizingV="hug",
                   fill=V(bg) if bg in COLORS else bg, cornerRadius=radius,
                   effects=[SHADOW_CARD] if shadow else [], **kw)


def circle_btn(parent, icon, size=44, bg="Surface", color="Text", shadow=True, icon_size=22):
    b = s.frame(parent, f"Button/{icon}", width=size, height=size, layout="horizontal", mainAlign="center",
                crossAlign="center", fill=V(bg) if bg in COLORS else bg, cornerRadius=999,
                effects=[SHADOW_SOFT] if shadow else [])
    s.icon(b, icon, icon_size, color)
    return b


def icon_tile(parent, icon, size=44, bg="Lavender", color="Primary", radius=999, icon_size=22):
    t = s.frame(parent, f"Tile/{icon}", width=size, height=size, layout="horizontal", mainAlign="center",
                crossAlign="center", fill=V(bg) if bg in COLORS else bg, cornerRadius=radius)
    s.icon(t, icon, icon_size, color)
    return t


def pill(parent, text, bg="Lavender", color="Primary", size=12, weight=700, icon=None, dot=None, pad=(5, 12)):
    p = s.frame(parent, f"Pill/{text}", layout="horizontal", gap=6, crossAlign="center", padding=[pad[0], pad[1], pad[0], pad[1]],
                sizingH="hug", sizingV="hug", fill=V(bg) if bg in COLORS else bg, cornerRadius=999)
    if dot:
        s.node("ellipse", p, "Dot", {"fill": V(dot) if dot in COLORS else dot}, width=7, height=7)
    if icon:
        s.icon(p, icon, size + 4, color)
    s.text(p, text, size, weight, color)
    return p


def section(parent, title, right=None, badge=None):
    h = row(parent, title, main="spaceBetween")
    left = row(h, "Title", grow=False, gap=8)
    s.text(left, title, 20, 800, letterSpacing="-2%")
    if badge:
        pill(left, badge, size=11, pad=(3, 9))
    if right:
        s.text(h, right, 14, 600, "Primary")
    return h


def label(parent, text, upper=False):
    return s.text(parent, text.upper() if upper else text, 11 if upper else 14, 700 if upper else 600,
                  "Text Muted", letterSpacing="6%" if upper else "0%")


def field(parent, title, value, icon, trailing=None, hint=None, hint_color="Text Subtle", placeholder=False,
          upper=False):
    f = col(parent, title, gap=10)
    lr = row(f, "Label", main="spaceBetween")
    label(lr, title, upper)
    if hint:
        s.text(lr, hint, 13, 600 if hint_color == "Primary" else 500, hint_color)
    box = row(f, "Input", gap=12, padding=[0, 18, 0, 18], fill=V("Lavender Low"), cornerRadius=20,
              height=54, sizingV="fixed")
    s.icon(box, icon, 22, "Text Muted")
    s.text(box, value, 15, 500, "Text Subtle" if placeholder else "Text", sizingH="fill",
           textAutoResize="truncate", maxLines=1, letterSpacing="4%" if value.startswith("•") else "0%")
    if trailing:
        s.icon(box, trailing, 22, "Text Muted")
    return f


def toggle(parent, on=True):
    t = s.frame(parent, "Toggle", width=50, height=30, layout="horizontal", padding=3, crossAlign="center",
                mainAlign="max" if on else "min", fill=V("Primary") if on else V("Lavender Strong"), cornerRadius=999)
    s.node("ellipse", t, "Knob", {"fill": "#FFFFFF", "effects": [SHADOW_SOFT]}, width=24, height=24)
    return t


def divider_or(parent):
    d = row(parent, "Divider", gap=14)
    s.node("rectangle", d, "Line", {"fill": V("Outline"), "opacity": 0.5, "sizingH": "fill"}, height=1)
    s.text(d, "OR CONTINUE WITH", 12, 700, "Text Muted", letterSpacing="8%")
    s.node("rectangle", d, "Line", {"fill": V("Outline"), "opacity": 0.5, "sizingH": "fill"}, height=1)


def social(parent):
    r = row(parent, "Social", gap=14)
    for name, label_, color in (("google", "Google", "#4285F4"), ("apple", "Apple", "#1A1A29")):
        b = row(r, f"Social/{label_}", gap=10, main="center", height=54, sizingV="fixed",
                fill=V("Surface"), cornerRadius=20, effects=[SHADOW_CARD])
        ic = s.frame(b, f"logo/{name}", width=20, height=20)
        s.node("vector", ic, name, {"fill": color, "stroke": "none"}, path=brand_path(name, 20))
        s.text(b, label_, 15, 700)


def logo(parent, size=48):
    s.instance("c_logo", parent)


def primary(parent, text, icon=True):
    b = s.instance("c_button", parent, props={"Label": text, "Show Icon": icon})
    s.set(b, sizingH="fill")
    return b


def screen(name, i, height=None):
    sc = s.frame(None, name, as_=f"scr_{i}", x=i * (W + GAP_X), y=0, width=W, layout="vertical",
                 sizingV="fixed" if height else "hug", fill=V("Background"), clip=True,
                 **({"height": height} if height else {}))
    s.set(s.instance("c_status", sc), sizingH="fill")
    return sc


def content(sc, pad_bottom=32, gap=24, top=8):
    return s.frame(sc, "Content", layout="vertical", padding=[top, PAD, pad_bottom, PAD], gap=gap,
                   sizingH="fill", sizingV="hug")


def bottom_nav(sc, active, fab=True):
    wrap = s.frame(sc, "Bottom", width=W, height=84, sizingH="fill")
    s.instance("c_nav", wrap, x=0, y=0, props={"Active": active})
    if fab:
        s.instance("c_fab", wrap, x=W - PAD - 58, y=-74)


def topbar(parent, title, left="arrow_back", right=None, subtitle=None):
    t = row(parent, "Top Bar", main="spaceBetween")
    circle_btn(t, left) if left else s.frame(t, "spacer", width=44, height=44)
    mid = col(t, "Title", gap=2, grow=False, cross="center")
    s.text(mid, title, 18, 800, letterSpacing="-2%")
    if subtitle:
        s.text(mid, subtitle, 13, 500, "Text Muted")
    circle_btn(t, right) if right else s.frame(t, "spacer", width=44, height=44)
    return t


def progress(parent, pct, width, color=None, height=8, track="Lavender"):
    tr = s.frame(parent, "Track", width=width, height=height, fill=V(track), cornerRadius=999, clip=True,
                 sizingH="fill")
    s.node("rectangle", tr, "Bar", {"fills": [color] if color else [GRAD], "cornerRadius": 999},
           width=max(height, round(width * pct)), height=height)
    return tr


# ---------------------------------------------------------------- extra components
def components(cx):
    s.add("page.select", {"index": 1})
    # Logo
    lg = s.frame(None, "Logo", as_="c_logo", x=cx, y=0, width=48, height=48, layout="horizontal", mainAlign="center",
                 crossAlign="center", fills=[GRAD], cornerRadius=16, effects=[SHADOW_SOFT])
    star = s.frame(lg, "mark", width=24, height=24)
    s.node("vector", star, "Spark", {"fill": "#FFFFFF", "stroke": "none"}, path=STAR)
    s.component("c_logo")
    # Primary button
    b = s.frame(None, "Button/Primary", as_="c_button", x=cx, y=100, width=INNER, height=56, layout="horizontal",
                gap=8, mainAlign="center", crossAlign="center", fills=[GRAD], cornerRadius=999, effects=[SHADOW_FAB])
    s.text(b, "Sign In", 16, 700, "#FFFFFF", name="Label", as_="btn_label")
    s.icon(b, "arrow_forward", 20, "#FFFFFF", as_="btn_icon")
    s.component("c_button")
    s.text_prop("c_button", "Label", "btn_label")
    s.bool_prop("c_button", "Show Icon", "btn_icon", True)
    cx += INNER + 80

    # Task card with Priority variants
    STY = {
        "High": dict(stripe="Danger", chip=("High Priority", "Danger Soft", "Danger", "Danger"),
                     due=("schedule", "Danger Soft", "Danger")),
        "Medium": dict(stripe="Primary", chip=("Medium Priority", "Lavender", "Primary", None),
                       due=("calendar_today", "Lavender Low", "Text Muted")),
        "Low": dict(stripe="#8981FF", chip=("Low Priority", "Lavender Low", "Text Muted", None),
                    due=("calendar_today", "Lavender Low", "Text Muted")),
        "Done": dict(stripe="Success", chip=("Completed", "Lavender Low", "Text Muted", None),
                     due=("done_all", "Lavender Low", "Text Muted")),
    }
    mains = []
    for k, (pri, st) in enumerate(STY.items()):
        p = f"tc_{pri}_"
        stripe = V(st["stripe"]) if st["stripe"] in COLORS else st["stripe"]
        body = s.frame(None, f"Priority={pri}", as_=f"c_tc_{pri}", x=cx, y=k * 300, width=INNER, layout="vertical",
                       gap=12, padding=[18, 20, 18, 23], sizingV="hug", fill=V("Surface"), cornerRadius=24,
                       effects=[SHADOW_CARD], stroke=stripe, strokeAlign="inside", strokeTopWeight=0,
                       strokeRightWeight=0, strokeBottomWeight=0, strokeLeftWeight=5, strokesIncluded=False)
        top = row(body, "Top", gap=8)
        ctext, cbg, cfg, cdot = st["chip"]
        if pri == "Done":
            pill(top, ctext, cbg, cfg, icon="check_circle")
        else:
            pill(top, ctext, cbg, cfg, dot=cdot)
        pj = s.frame(top, "Project", layout="horizontal", padding=[5, 12, 5, 12], sizingH="hug", sizingV="hug",
                     fill=V("Lavender"), cornerRadius=999)
        s.text(pj, "Fintech Revamp", 12, 700, "Primary", name="Project", as_=p + "project")
        s.frame(top, "spacer", height=1, sizingH="fill")
        if pri == "Done":
            ck = s.frame(top, "Check", width=26, height=26, fill=V("Success"), cornerRadius=999, layout="horizontal",
                         mainAlign="center", crossAlign="center")
            s.icon(ck, "check", 18, "#FFFFFF")
        else:
            s.frame(top, "Check", width=26, height=26, fill=V("Lavender"), cornerRadius=999)
        tx = col(body, "Text", gap=4)
        s.text(tx, "Sign-off on Core Banking UI Audit", 17, 800, "Text Subtle" if pri == "Done" else "Text",
               name="Title", as_=p + "title", sizingH="fill", textAutoResize="truncate", maxLines=1,
               letterSpacing="-2%", textDecoration="strikethrough" if pri == "Done" else "none")
        s.text(tx, "4 of 5 critical security blockers resolved", 13, 500, "Text Muted", name="Subtitle",
               as_=p + "sub", sizingH="fill", textAutoResize="height")
        pr = col(body, "Progress", gap=8)
        pl = row(pr, "Progress Label", main="spaceBetween")
        s.text(pl, "Completed" if pri == "Done" else "Progress", 12, 700, "Text Muted")
        s.text(pl, "80%", 12, 700, "Success" if pri == "Done" else "Primary", name="Percent", as_=p + "pct")
        progress(pr, 1.0 if pri == "Done" else 0.8, INNER - 43, color="#22C55E" if pri == "Done" else None)
        ft = row(body, "Footer", gap=8, main="spaceBetween")
        ic, dbg, dfg = st["due"]
        dc = s.frame(ft, "Due", layout="horizontal", gap=6, crossAlign="center", padding=[6, 12, 6, 10],
                     sizingH="hug", sizingV="hug", fill=V(dbg), cornerRadius=999)
        s.icon(dc, ic, 16, dfg)
        s.text(dc, "Today, 5:30 PM", 13, 700, dfg, name="Due", as_=p + "due")
        right = row(ft, "Right", gap=6, grow=False)
        avatars(right, ["s06-02.jpg", "s06-03.jpg"], 30, "+2")
        s.icon(right, "chevron_right", 20, "Text Subtle")
        s.component(f"c_tc_{pri}")
        mains.append(s.ref(f"c_tc_{pri}"))
    s.add("component.combineVariants", {"ids": mains}, as_="c_tc")
    s.set("c_tc", name="Task Card")
    for prop, key in (("Title", "title"), ("Subtitle", "sub"), ("Project", "project"), ("Percent", "pct"),
                      ("Due", "due")):
        s.add("component.addProperty", {"id": s.ref("c_tc"), "name": prop, "type": "text",
                                        "layer": s.ref(f"tc_High_{key}")})
        for pri in ("Medium", "Low", "Done"):
            s.add("component.bindProperty", {"layer": s.ref(f"tc_{pri}_{key}"), "property": prop})
    s.add("page.select", {"index": 0})


# ================================================================ screens
def onboarding(i):
    sc = screen("01 Onboarding", i, height=844)
    top = row(sc, "Brand", main="spaceBetween", padding=[8, PAD, 0, PAD])
    b = row(top, "Logo", gap=10, grow=False)
    s.instance("c_logo", b)
    wm = row(b, "Wordmark", gap=0, grow=False)
    s.text(wm, "Flow", 20, 800, letterSpacing="-2%")
    s.text(wm, "Task", 20, 800, "Primary", letterSpacing="-2%")
    pill(top, "Skip", "Surface", "Text Subtle", 13, 600, pad=(6, 14))
    art = s.frame(sc, "Illustration", sizingH="fill", sizingV="fill", height=380)
    imp = s.add("file.import", {"path": str(ROOT / "stitch" / "00-illustration.svg")})
    s.add("node.reparent", {"ids": [s.ref(imp)], "parent": s.ref(art)})
    s.set(s.ref(imp), x=-5, y=12, name="Team clock illustration")
    cd = s.frame(sc, "Intro Card", layout="vertical", gap=18, padding=[30, 28, 22, 28], sizingH="fill", sizingV="hug",
                 fills=[{"type": "linearGradient", "stops": ["#5550BD", "#4B45B2"], "from": [0.5, 0], "to": [0.5, 1]}],
                 cornerRadius=[36, 36, 0, 0])
    dots = row(cd, "Pager", gap=6, grow=False)
    s.frame(dots, "Active", width=24, height=6, fill="#FFFFFF", cornerRadius=999)
    for _ in range(2):
        s.frame(dots, "Dot", width=6, height=6, fill="#FFFFFF66", cornerRadius=999)
    s.text(cd, "Manage your day\nin detail", 32, 800, "#FFFFFF", letterSpacing="-3%", lineHeight=38)
    s.text(cd, "Break your task into small pieces and make it easy", 15, 500, "#FFFFFFCC",
           sizingH="fill", textAutoResize="height", lineHeight=22)
    ft = row(cd, "Footer", main="spaceBetween", padding=[14, 0, 0, 0])
    t = col(ft, "Step", gap=2, grow=False)
    s.text(t, "Step 1 of 3", 12, 600, "#FFFFFFA6")
    s.text(t, "Get Started", 16, 700, "#FFFFFF")
    nb = s.frame(ft, "Next", width=60, height=60, layout="horizontal", mainAlign="center", crossAlign="center",
                 fill="#FFFFFF", cornerRadius=999, effects=[SHADOW_FAB])
    s.icon(nb, "arrow_forward", 26, "Primary")
    hb = row(cd, "Home Indicator", main="center", padding=[10, 0, 0, 0])
    s.frame(hb, "Bar", width=120, height=5, fill="#FFFFFF59", cornerRadius=999)


def login(i):
    sc = screen("02 Login", i)
    c = content(sc, 36)
    hero = col(c, "Hero", gap=10, cross="center", padding=[12, 0, 0, 0])
    lw = s.frame(hero, "Logo", width=72, height=72)
    lg = s.instance("c_logo", lw, x=0, y=0)
    s.set(lg, width=64, height=64, cornerRadius=22)
    bd = s.frame(lw, "Badge", width=24, height=24, x=48, y=48, fill=V("Success"), cornerRadius=999,
                 layout="horizontal", mainAlign="center", crossAlign="center", stroke="#FFFFFF", strokeWeight=3)
    s.icon(bd, "check", 14, "#FFFFFF")
    tag = row(hero, "Tag", gap=8, grow=False)
    s.text(tag, "FLOWTASK", 12, 800, "Primary", letterSpacing="8%")
    s.node("ellipse", tag, "Dot", {"fill": V("Primary Soft")}, width=5, height=5)
    s.text(tag, "Workspace", 12, 500, "Text Muted", letterSpacing="4%")
    s.text(hero, "Welcome Back!", 32, 800, letterSpacing="-3%")
    s.text(hero, "Enter your credentials to continue your daily focus flow.", 15, 500, "Text Muted",
           width=300, textAlign="center", textAutoResize="height", lineHeight=22)
    cd = card(c, "Form", pad=24, gap=20, radius=28)
    field(cd, "Email Address", "sarah.jenkins@flowtask.com", "mail", hint="Work or personal")
    field(cd, "Password", "••••••••••••••", "lock", trailing="visibility_off", hint="Forgot Password?",
          hint_color="Primary")
    opt = row(cd, "Options", main="spaceBetween")
    kr = row(opt, "Remember", gap=10, grow=False)
    rb = s.frame(kr, "Radio", width=22, height=22, fill=V("Primary"), cornerRadius=999, layout="horizontal",
                 mainAlign="center", crossAlign="center")
    s.icon(rb, "check", 14, "#FFFFFF")
    s.text(kr, "Keep me focused", 14, 600, "Text Muted")
    fid = row(opt, "Face ID", gap=6, grow=False)
    s.icon(fid, "face", 20, "Primary")
    s.text(fid, "Face ID", 14, 700, "Primary")
    primary(cd, "Sign In")
    divider_or(c)
    social(c)
    sg = row(c, "Sign up", gap=6, main="center")
    s.text(sg, "Don't have an account?", 15, 500, "Text Muted")
    s.text(sg, "Sign Up", 15, 800, "Primary")
    st = row(c, "Stat", main="center")
    pill(st, "18.4k tasks checked off today", "Lavender", "Text Muted", 13, 600, dot="Success", pad=(8, 16))


def register(i):
    sc = screen("03 Register", i)
    c = content(sc, 36, gap=22)
    topbar(c, "Register")
    h = col(c, "Heading", gap=6)
    s.text(h, "Create Account", 28, 800, letterSpacing="-3%")
    s.text(h, "Start organizing your day with calm, focused momentum.", 15, 500, "Text Muted",
           sizingH="fill", textAutoResize="height", lineHeight=22)
    cd = card(c, "Form", pad=24, gap=18, radius=28)
    field(cd, "Full Name", "e.g. Sarah Jenkins", "person", placeholder=True, upper=True)
    field(cd, "Email Address", "name@example.com", "mail", placeholder=True, upper=True)
    pw = field(cd, "Password", "••••••••••••", "lock", trailing="visibility_off", upper=True)
    meter = row(pw, "Strength", gap=6)
    for k in range(4):
        s.frame(meter, "Segment", height=5, sizingH="fill", cornerRadius=999,
                **({"fills": [GRAD]} if k < 3 else {"fill": V("Lavender Strong")}))
    s.text(meter, "Strong", 13, 700, "Primary")
    field(cd, "Confirm Password", "••••••••••••", "lock_reset", trailing="visibility_off", upper=True)
    ag = row(cd, "Agree", gap=12, cross="min")
    cb = s.frame(ag, "Checkbox", width=24, height=24, fill=V("Primary"), cornerRadius=8, layout="horizontal",
                 mainAlign="center", crossAlign="center")
    s.icon(cb, "check", 16, "#FFFFFF")
    tx = s.frame(ag, "Terms", layout="horizontal", wrap=True, gap=4, crossGap=2, sizingH="fill", sizingV="hug")
    for w, link in (("I agree to the", False), ("Terms of Service", True), ("and", False), ("Privacy Policy.", True)):
        s.text(tx, w, 14, 700 if link else 500, "Primary" if link else "Text Muted",
               textDecoration="underline" if link else "none")
    primary(cd, "Sign Up")
    divider_or(c)
    social(c)
    lg = row(c, "Log in", gap=6, main="center")
    s.text(lg, "Already have an account?", 15, 500, "Text Muted")
    s.text(lg, "Log In", 15, 800, "Primary")


def home(i):
    sc = screen("04 Home", i)
    c = content(sc, 80)
    hdr = row(c, "Header", gap=12)
    avatar(hdr, "home-02.jpg", 48, ring=False)
    txt = col(hdr, "Greeting", gap=2)
    s.text(txt, "Hello,", 13, 600, "Text Muted")
    s.text(txt, "Meifta Fauziyah", 18, 800, letterSpacing="-2%", sizingH="fill", textAutoResize="height")
    sub = row(txt, "Subtitle", gap=4)
    s.text(sub, "3 Task", 12, 700, "Primary")
    s.text(sub, "waiting for you today", 12, 500, "Text Muted", sizingH="fill", textAutoResize="height")
    circle_btn(hdr, "search")
    bell = circle_btn(hdr, "notifications")
    s.node("ellipse", bell, "Badge", {"fill": V("Primary"), "absolute": True, "stroke": "#FFFFFF", "strokeWeight": 2},
           width=9, height=9, x=26, y=10)
    section(c, "On Going Task", "See more")
    grid = s.frame(c, "Ongoing Grid", layout="horizontal", wrap=True, gap=14, crossGap=14, sizingH="fill", sizingV="hug")
    inner = (INNER - 14) // 2 - 32
    for k, (title, pct, due, extra, tone, imgs) in enumerate([
        ("Mobile App Design", 0.10, "Oct 24, 10:00", "+3", "White", ("home-03.jpg", "home-04.jpg")),
        ("Dashboard UI", 0.80, "Oct 25, 14:30", "+2", "Lavender", ("home-05.jpg", "home-06.jpg")),
        ("UX Research", 0.90, "Oct 26, 16:00", "+1", "Lavender", ("home-07.jpg", "home-08.jpg")),
        ("Design System", 0.50, "Oct 28, 11:00", "+4", "White", ("home-09.jpg", "home-10.jpg")),
    ]):
        inst = s.instance("c_og", grid, props={"Tone": tone, "Title": title, "Percent": f"{round(pct * 100)}%",
                                               "Due": due, "Extra": extra})
        s.set(s.find(inst, "Bar"), width=max(8, round(inner * pct)))
        s.image(s.find(inst, "Avatar 1"), imgs[0])
        s.image(s.find(inst, "Avatar 2"), imgs[1])
    section(c, "Today Task", "See more")
    lst = col(c, "Today List", gap=12)
    for title, time, tag, done in [("Client Wireframe Review", "10.00 - 11.00", "FlowTask", "false"),
                                   ("Design System Sync", "13.00 - 14.00", "Internal", "true"),
                                   ("Prototype Usability Test", "15.30 - 16.30", "Research", "false"),
                                   ("Update Iconography Set", "17.00 - 17.45", "UI Kit", "false")]:
        inst = s.instance("c_td", lst, props={"Done": done, "Title": title, "Time": time})
        s.set(inst, sizingH="fill")
        s.add("text.set", {"id": s.find(inst, "Label"), "characters": tag})
    bottom_nav(sc, "Home")


def calendar(i):
    sc = screen("05 Calendar", i)
    c = content(sc, 80, gap=22)
    topbar(c, "Calendar Task", subtitle="February 2025", right="search")
    months = row(c, "Months", gap=8, main="spaceBetween")
    for m in ("Nov", "Dec", "Jan", "February", "Mar"):
        if m == "February":
            p = s.frame(months, m, layout="horizontal", gap=8, crossAlign="center", padding=[9, 18, 9, 18],
                        sizingH="hug", sizingV="hug", fill=V("Primary Dark"), cornerRadius=999, effects=[SHADOW_SOFT])
            s.text(p, m, 14, 700, "#FFFFFF")
            s.node("ellipse", p, "Dot", {"fill": "#53E16F"}, width=7, height=7)
        else:
            s.text(months, m, 14, 600, "Text Subtle")
    wk = row(c, "Week", main="spaceBetween", padding=[18, 16, 18, 16], fill=V("Surface"), cornerRadius=28,
             effects=[SHADOW_CARD])
    for day, num in zip(("Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"), range(12, 19)):
        d = col(wk, day, gap=8, grow=False, cross="center")
        on, today = num == 15, num == 14
        s.text(d, day, 13, 700 if (on or today) else 600, "Primary" if on else ("Text" if today else "Text Subtle"))
        n = s.frame(d, "Num", width=40, height=40, layout="horizontal", mainAlign="center", crossAlign="center",
                    cornerRadius=999, fill=V("Primary") if on else ("#1A1A29" if today else "none"),
                    effects=[SHADOW_FAB] if on else [])
        s.text(n, str(num), 19, 700, "#FFFFFF" if (on or today) else "Text Muted")
        s.node("ellipse", d, "Dot", {"fill": V("Primary Soft") if today else "none"}, width=5, height=5)
    th = row(c, "Timeline Header", main="spaceBetween")
    tl = row(th, "Left", gap=10, grow=False)
    s.text(tl, "Timeline", 20, 800, letterSpacing="-2%")
    pill(tl, "3 Tasks Today", size=12, pad=(4, 10))
    fm = row(th, "Focus", gap=6, grow=False)
    s.text(fm, "Focus Mode", 14, 700, "Primary")
    s.icon(fm, "tune", 18, "Primary")

    tlc = col(c, "Timeline", gap=14)

    def time_label(parent, t, ampm=None, strong=True):
        tc = col(parent, "Time", gap=0, grow=False)
        s.set(tc, width=52, sizingH="fixed")
        s.text(tc, t, 14, 800 if strong else 600, "Text" if strong else "Text Subtle")
        if ampm:
            s.text(tc, ampm, 11, 600, "Text Subtle")

    def gap_row(t, note=None):
        r = row(tlc, f"Slot {t}", gap=10)
        time_label(r, t, strong=False)
        s.node("ellipse", r, "Dot", {"fill": V("Lavender Strong")}, width=9, height=9)
        s.node("rectangle", r, "Line", {"fill": V("Lavender Strong"), "sizingH": "fill"}, height=1)
        if note:
            s.text(r, note, 12, 500, "Text Subtle")

    def event(t, ampm, chip, chip_dark, time, title, desc, imgs, extra, foot):
        r = row(tlc, f"Event {t}", gap=10, cross="min")
        time_label(r, t, ampm)
        cd = card(r, title, pad=18, gap=10, bg="Lavender", radius=24, shadow=False)
        tp = row(cd, "Top", main="spaceBetween")
        pill(tp, chip, "Primary Dark" if chip_dark else "Surface", "#FFFFFF" if chip_dark else "Primary", 12,
             pad=(4, 10))
        tm = row(tp, "Time", gap=4, grow=False)
        s.icon(tm, "schedule", 15, "Primary")
        s.text(tm, time, 12, 700, "Text Muted")
        s.text(cd, title, 17, 800, sizingH="fill", textAutoResize="height", letterSpacing="-2%")
        s.text(cd, desc, 13, 500, "Text Muted", sizingH="fill", textAutoResize="truncate", maxLines=1)
        ft = row(cd, "Footer", main="spaceBetween", padding=[4, 0, 0, 0])
        avatars(ft, imgs, 30, extra)
        foot(ft)

    event("10.00", "AM", "FlowTask Core", False, "10.00 - 11.30", "Mobile App Wireframe Review",
          "Evaluate onboarding touchpoints, micro-interactions and empty states",
          ["s05-02.jpg", "s05-03.jpg"], "+3",
          lambda f: circle_btn(f, "task_alt", 36, "Surface", "Text Muted", False, 20))
    gap_row("11.00")
    event("12.00", "PM", "UI Kit", True, "12.30 - 14.00", "Design System Architecture",
          "Audit typography scale, indigo tokens and spacing primitives",
          ["s05-04.jpg", "s05-05.jpg"], "+1",
          lambda f: pill(f, "Up Next", "Surface", "Primary", 12, dot="Primary", pad=(5, 12)))
    gap_row("13.00")
    gap_row("14.00")
    event("15.00", "PM", "Strategy", False, "15.00 - 16.00", "Client Presentation Deck",
          "Sprint deliverables, user engagement metrics and next steps",
          ["s05-06.jpg", "s05-07.jpg"], "+4",
          lambda f: pill(f, "Google Meet", "Surface", "Text Muted", 12, icon="videocam", pad=(5, 12)))
    gap_row("16.00", "End of scheduled blocks")
    ow = row(c, "Open Window", gap=12, padding=[16, 16, 16, 16], fill=V("Lavender Low"), cornerRadius=24)
    circle_btn(ow, "bolt", 44, "Surface", "Primary", False)
    t = col(ow, "Text", gap=2)
    s.text(t, "16.00 - 18.00 Open Window", 14, 800, sizingH="fill", textAutoResize="truncate", maxLines=1)
    s.text(t, "2 hours of deep focus available", 12, 500, "Text Muted", sizingH="fill", textAutoResize="height")
    pill(ow, "Plan Focus", "Lavender", "Primary", 13, pad=(8, 14))
    bottom_nav(sc, "Calendar")


def my_tasks(i):
    sc = screen("06 My Tasks", i)
    c = content(sc, 80, gap=20)
    h = row(c, "Header", main="spaceBetween")
    t = col(h, "Title", gap=4)
    s.text(t, "My Tasks", 30, 800, letterSpacing="-3%")
    sub = row(t, "Summary", gap=8)
    s.node("ellipse", sub, "Dot", {"fill": V("Primary")}, width=7, height=7)
    s.text(sub, "12 tasks active • 4 completed today", 14, 500, "Text Muted")
    circle_btn(h, "swap_vert", 48, "Lavender", "Primary", False)
    sr = row(c, "Search", gap=12)
    sb = row(sr, "Search Field", gap=10, padding=[0, 18, 0, 18], height=54, sizingV="fixed", fill=V("Surface"),
             cornerRadius=999, effects=[SHADOW_CARD])
    s.icon(sb, "search", 22, "Text Subtle")
    s.text(sb, "Search deliverables, tags, team...", 15, 500, "Text Subtle", sizingH="fill",
           textAutoResize="truncate", maxLines=1)
    circle_btn(sr, "tune", 54, "Surface", "Text")
    chips = s.frame(c, "Filters", layout="horizontal", gap=8, sizingH="fill", sizingV="hug", clip=True)
    for k, ch in enumerate(("All (12)", "To Do", "In Progress", "Completed")):
        pill(chips, ch, "Primary" if k == 0 else "Surface", "#FFFFFF" if k == 0 else "Text Muted", 14,
             600, pad=(10, 18))
    lst = col(c, "Task List", gap=16)
    inner = INNER - 43
    for pri, title, subt, proj, pct, due, imgs in [
        ("High", "Sign-off on Core Banking UI Audit", "4 of 5 critical security blockers resolved", "Fintech Revamp",
         0.80, "Today, 5:30 PM", ("s06-02.jpg", "s06-03.jpg")),
        ("Medium", "Design Tokens & Micro-animations", "5 of 12 interactive component states drafted",
         "Design System v2.4", 0.42, "Oct 28, 2024", ("s06-04.jpg", "s06-05.jpg")),
        ("Low", "App Store Screenshots & Video", "1 of 6 localized video variants exported", "Q4 Launch Campaign",
         0.16, "Nov 02, 2024", ("s06-06.jpg", "s06-07.jpg")),
        ("Done", "Cloud Datastore Latency Fix", "All 8 database read replicas verified", "Sprint 38", 1.0,
         "Yesterday, 4:15 PM", ("s06-08.jpg", "s06-02.jpg")),
    ]:
        inst = s.instance("c_tc", lst, props={"Priority": pri, "Title": title, "Subtitle": subt, "Project": proj,
                                              "Percent": f"{round(pct * 100)}%", "Due": due})
        s.set(inst, sizingH="fill")
        s.set(s.find(inst, "Bar"), width=max(8, round(inner * pct)))
        s.image(s.find(inst, "Avatar 1"), imgs[0])
        s.image(s.find(inst, "Avatar 2"), imgs[1])
    bottom_nav(sc, "Tasks")


def add_task(i):
    sc = screen("07 Add Task", i)
    c = content(sc, 24, gap=22)
    topbar(c, "Add New Task", left="close")
    for lab, val, size in (("Task title", "Design System Architecture Review", 19),
                           ("Description", "Establish core token aliases, verify contrast compliance for dark/light "
                                           "themes, and synchronize typography tokens across Figma.", 14)):
        b = card(c, lab, pad=20, gap=8, bg="Lavender Low", shadow=False)
        label(b, lab, upper=True)
        s.text(b, val, size, 800 if size > 15 else 500, sizingH="fill", textAutoResize="height",
               lineHeight=22 if size < 15 else 26, letterSpacing="-2%" if size > 15 else "0%")
    cat = col(c, "Category", gap=12)
    label(cat, "Category")
    cr = s.frame(cat, "Chips", layout="horizontal", wrap=True, gap=8, crossGap=8, sizingH="fill", sizingV="hug")
    for k, (n, dot) in enumerate((("Work", "Primary Dark"), ("Personal", "Success"), ("Design", "Primary Soft"),
                                  ("Meeting", "Warning"))):
        pill(cr, n, "Lavender Strong" if k == 0 else "Surface", "Primary Dark" if k == 0 else "Text Muted", 14,
             700 if k == 0 else 600, dot=dot, pad=(9, 16))
    sch = col(c, "Schedule", gap=12)
    label(sch, "Schedule & Time")
    dd = row(sch, "Due Date", gap=14, padding=16, fill=V("Surface"), cornerRadius=24, effects=[SHADOW_CARD])
    icon_tile(dd, "calendar_today", 46, radius=16)
    t = col(dd, "Text", gap=2)
    s.text(t, "Due Date", 12, 600, "Text Muted")
    s.text(t, "Wednesday, Feb 15, 2025", 17, 800, letterSpacing="-2%")
    s.icon(dd, "chevron_right", 22, "Text Subtle")
    tr = row(sch, "Times", gap=12)
    for lab, val, ic in (("Start", "10:00 AM", "schedule"), ("End", "11:30 AM", "update")):
        b = row(tr, lab, gap=12, padding=16, fill=V("Surface"), cornerRadius=24, effects=[SHADOW_CARD])
        icon_tile(b, ic, 40, icon_size=20)
        t = col(b, "Text", gap=2)
        s.text(t, lab, 12, 600, "Text Muted")
        s.text(t, val, 17, 800)
    pr = col(c, "Priority", gap=12)
    label(pr, "Priority")
    seg = row(pr, "Segmented", gap=4, padding=4, fill=V("Lavender"), cornerRadius=999)
    for k, n in enumerate(("Low", "Medium", "High")):
        on = k == 2
        b = row(seg, n, gap=6, main="center", height=44, sizingV="fixed", cornerRadius=999,
                fill=V("Primary") if on else "none", effects=[SHADOW_SOFT] if on else [])
        if on:
            s.icon(b, "priority_high", 18, "#FFFFFF")
        s.text(b, n, 14, 700 if on else 600, "#FFFFFF" if on else "Text Muted")
    tm = col(c, "Team", gap=12)
    lr = row(tm, "Label", main="spaceBetween")
    label(lr, "Assigned Team")
    s.text(lr, "3 Collaborators", 13, 600, "Primary")
    tb = row(tm, "Team Card", main="spaceBetween", padding=16, fill=V("Lavender Low"), cornerRadius=24)
    avatars(tb, ["s07-00.jpg", "s07-01.jpg", "s07-02.jpg"], 44, "+2", 12)
    pill(tb, "Add", "Lavender", "Primary", 14, icon="person_add", pad=(9, 16))
    st = col(c, "Subtasks", gap=12)
    lr = row(st, "Label", main="spaceBetween")
    label(lr, "Subtasks (1/3)")
    s.text(lr, "33% completed", 13, 700, "Primary")
    sb = card(st, "Subtask List", pad=[8, 16, 12, 16], gap=0, bg="Lavender Low", shadow=False)
    for k, n in enumerate(("Audit color tokens and typography scale", "Draft component interaction specs",
                           "Share prototype with engineering lead")):
        r = row(sb, f"Subtask {k + 1}", gap=12, padding=[12, 0, 12, 0])
        if k == 0:
            ck = s.frame(r, "Check", width=26, height=26, fill="#166534", cornerRadius=999, layout="horizontal",
                         mainAlign="center", crossAlign="center")
            s.icon(ck, "check", 16, "#FFFFFF")
        else:
            s.frame(r, "Check", width=26, height=26, fill=V("Lavender Strong"), cornerRadius=999)
        s.text(r, n, 15, 500, "Text Subtle" if k == 0 else "Text", sizingH="fill", textAutoResize="truncate",
               maxLines=1, textDecoration="strikethrough" if k == 0 else "none")
        s.icon(r, "close", 18, "Text Subtle")
    ad = row(sb, "Add subtask", gap=8, padding=[10, 0, 4, 0])
    s.icon(ad, "add_circle", 20, "Primary")
    s.text(ad, "Add subtask", 14, 700, "Primary")
    rm = row(c, "Reminder", gap=14, padding=18, fill=V("Lavender Low"), cornerRadius=24)
    icon_tile(rm, "notifications_active", 48)
    t = col(rm, "Text", gap=2)
    s.text(t, "Set Reminder", 17, 800)
    s.text(t, "15 minutes before start", 13, 500, "Text Muted")
    toggle(rm, True)
    b = s.instance("c_button", c, props={"Label": "Create Task", "Show Icon": False})
    s.set(b, sizingH="fill")


def task_details(i):
    sc = screen("08 Task Details", i)
    c = content(sc, 24, gap=20)
    topbar(c, "Task Details", right="edit")
    hero = card(c, "Hero", pad=22, gap=14, radius=28)
    tp = row(hero, "Tags", main="spaceBetween")
    pill(tp, "Design System", "Lavender", "Primary", 12, dot="Primary")
    pill(tp, "High Priority", "Danger Soft", "Danger", 12, icon="priority_high")
    mid = row(hero, "Title Row", gap=14)
    s.text(mid, "Mobile App Wireframe & UI Review", 24, 800, sizingH="fill", textAutoResize="height",
           letterSpacing="-3%", lineHeight=30)
    ring = s.frame(mid, "Progress Ring", width=92, height=92)
    s.node("ellipse", ring, "Track", {"fill": V("Lavender"), "arcInner": 0.8}, width=92, height=92)
    s.node("ellipse", ring, "Value", {"fill": V("Primary"), "arcInner": 0.8, "arcStart": -90, "arcSweep": 245},
           width=92, height=92)
    rt = s.frame(ring, "Label", width=92, height=92, layout="vertical", mainAlign="center", crossAlign="center", gap=0)
    s.text(rt, "68%", 20, 800)
    s.text(rt, "IN PROGRESS", 8, 800, "Primary", letterSpacing="6%")
    meta = row(hero, "Meta", gap=8)
    s.text(meta, "FLOWTASK IOS", 12, 800, "Primary", letterSpacing="6%")
    s.node("ellipse", meta, "Dot", {"fill": V("Outline")}, width=4, height=4)
    s.text(meta, "Sprint #4", 12, 700, "Text Muted")
    info = row(c, "Info", gap=12, cross="min")
    for ic, lab, val, sub in (("calendar_today", "Due Date", "Feb 18, 2025", "In 3 days"),
                              ("schedule", "Timeline", "10:00 - 12:30", "2.5 hrs dedicated")):
        b = card(info, lab, pad=18, gap=8, bg="Lavender Low", shadow=False)
        hr = row(b, "Label", gap=6)
        s.icon(hr, ic, 18, "Primary")
        s.text(hr, lab, 13, 700, "Primary")
        s.text(b, val, 18, 800, letterSpacing="-2%")
        s.text(b, sub, 12, 500, "Text Muted")
    cb = row(c, "Collaborators", gap=12, padding=16, fill=V("Surface"), cornerRadius=24, effects=[SHADOW_CARD])
    avatars(cb, ["s08-00.jpg", "s08-01.jpg", "s08-02.jpg"], 36, "+2")
    t = col(cb, "Text", gap=2)
    s.text(t, "5 Collaborators", 15, 800)
    s.text(t, "Design Core Team", 12, 500, "Text Muted")
    circle_btn(cb, "person_add", 40, "Lavender", "Primary", False, 20)
    section(c, "Description")
    d = card(c, "Description Card", pad=20)
    s.text(d, "Finalize high-fidelity wireframes, interaction specs, and component states for the FlowTask iOS "
              "application. Align design tokens and verify accessibility compliance across light and dark modes "
              "before engineering kickoff.", 14, 500, "Text Muted", sizingH="fill", textAutoResize="height",
           lineHeight=22)
    sh = row(c, "Subtasks Header", main="spaceBetween")
    l = row(sh, "Left", gap=8, grow=False)
    s.text(l, "Subtasks", 20, 800, letterSpacing="-2%")
    pill(l, "5", size=11, pad=(3, 9))
    pill(sh, "3 of 5 done", "Lavender", "Primary", 12, icon="checklist", pad=(5, 12))
    progress(c, 0.6, INNER)
    lst = col(c, "Subtask List", gap=10)
    for k, (n, done, img) in enumerate((("Audit typography scale & color contrast", True, None),
                                        ("Draft mobile navigation and tab bar", True, None),
                                        ("Review onboarding carousel illustrations", True, None),
                                        ("Export iconography set and SVG assets", False, "s08-03.jpg"),
                                        ("Handoff prototype for engineering review", False, "s08-04.jpg"))):
        r = row(lst, f"Subtask {k + 1}", gap=12, padding=[14, 16, 14, 16], fill=V("Surface"), cornerRadius=20,
                effects=[SHADOW_CARD])
        if done:
            ck = s.frame(r, "Check", width=24, height=24, fill=V("Success"), cornerRadius=999, layout="horizontal",
                         mainAlign="center", crossAlign="center")
            s.icon(ck, "check", 16, "#FFFFFF")
        else:
            s.frame(r, "Check", width=24, height=24, fill="none", cornerRadius=999, stroke=V("Lavender Strong"),
                    strokeWeight=3)
        s.text(r, n, 14, 600, "Text Subtle" if done else "Text", sizingH="fill", textAutoResize="truncate",
               maxLines=1, textDecoration="strikethrough" if done else "none")
        if done:
            s.text(r, "Done", 12, 600, "Text Subtle")
        else:
            avatar(r, img, 24, ring=False)
    ab = row(c, "Add Subtask", gap=8, main="center", height=50, sizingV="fixed", fill=V("Lavender"), cornerRadius=18)
    s.icon(ab, "add_circle", 20, "Primary")
    s.text(ab, "Add New Subtask", 14, 700, "Primary")
    ah = row(c, "Attachments Header", main="spaceBetween")
    l = row(ah, "Left", gap=8, grow=False)
    s.text(l, "Attachments", 20, 800, letterSpacing="-2%")
    pill(l, "3", size=11, pad=(3, 9))
    up = row(ah, "Upload", gap=4, grow=False)
    s.icon(up, "upload_file", 18, "Primary")
    s.text(up, "Upload", 14, 700, "Primary")
    fr = row(c, "Files", gap=12, cross="min")
    for name, size_, kind, bg, fg, ic in (("FlowTask_v2.fig", "14.2 MB", "FIG", "Lavender", "Primary", "draw"),
                                          ("Design_Specs.pdf", "3.8 MB", "PDF", "Danger Soft", "Danger", "description")):
        f = card(fr, name, pad=12, gap=10, radius=22)
        pv = s.frame(f, "Preview", height=96, sizingH="fill", fill=V(bg), cornerRadius=16, layout="horizontal",
                     mainAlign="center", crossAlign="center")
        s.icon(pv, ic, 34, fg)
        bdg = s.frame(pv, "Kind", layout="horizontal", padding=[2, 8, 2, 8], sizingH="hug", sizingV="hug",
                      fill="#FFFFFFB3", cornerRadius=999, absolute=True, x=8, y=8)
        s.text(bdg, kind, 10, 800, fg)
        t = col(f, "Meta", gap=2, padding=[0, 4, 4, 4])
        s.text(t, name, 13, 700, sizingH="fill", textAutoResize="truncate", maxLines=1)
        s.text(t, size_, 12, 500, "Text Muted")
    section(c, "Activity", "View all", badge="4")
    for img, who, when, msg in (("s08-06.jpg", "Sarah Jenkins", "2h ago",
                                 "Added the updated tokens for the lavender background cards and verified font contrasts."),
                                ("s08-07.jpg", "Alex Rivera", "Yesterday",
                                 "Looking great! Checking the iOS status bar padding and safe area margins on a physical device.")):
        r = row(c, who, gap=12, cross="min", padding=18, fill=V("Surface"), cornerRadius=22, effects=[SHADOW_CARD])
        avatar(r, img, 40, ring=False)
        t = col(r, "Body", gap=4)
        hr = row(t, "Head", main="spaceBetween")
        s.text(hr, who, 15, 800)
        s.text(hr, when, 12, 500, "Text Subtle")
        s.text(t, msg, 14, 500, "Text Muted", sizingH="fill", textAutoResize="height", lineHeight=21)
    cm = row(c, "Comment", gap=10, padding=[6, 6, 6, 20], height=56, sizingV="fixed", fill=V("Surface"),
             cornerRadius=999, effects=[SHADOW_CARD])
    s.text(cm, "Write a comment or update...", 14, 500, "Text Subtle", sizingH="fill")
    circle_btn(cm, "send", 44, "Primary", "#FFFFFF", False, 20)
    act = row(c, "Actions", gap=12, padding=[8, 0, 0, 0])
    ed = row(act, "Edit", gap=8, main="center", height=56, sizingV="fixed", fill=V("Surface"), cornerRadius=999,
             stroke=V("Lavender Strong"), strokeWeight=1.5)
    s.set(ed, sizingH="fixed", width=120)
    s.icon(ed, "edit", 20, "Primary")
    s.text(ed, "Edit", 16, 700, "Primary")
    b = s.instance("c_button", act, props={"Label": "Mark as Complete", "Show Icon": False})
    s.set(b, sizingH="fill")


def profile(i):
    sc = screen("09 Profile", i)
    c = content(sc, 40, gap=22)
    pc = card(c, "Profile Card", pad=[22, 22, 26, 22], gap=12, radius=32)
    s.set(pc, crossAlign="center")
    tb = circle_btn(pc, "tune", 40, "Lavender", "Primary", False, 20)
    s.set(tb, absolute=True, x=INNER - 62, y=18)
    aw = s.frame(pc, "Avatar", width=104, height=104)
    av = s.node("ellipse", aw, "Photo", {"fill": V("Lavender Strong"), "stroke": V("Primary Soft"), "strokeWeight": 3,
                                         "strokeAlign": "outside"}, width=100, height=100, x=2, y=2)
    s.image(s.ref(av), "home-02.jpg")
    s.node("ellipse", aw, "Online", {"fill": V("Success"), "stroke": "#FFFFFF", "strokeWeight": 3}, width=20,
           height=20, x=80, y=78)
    s.text(pc, "Meifta Fauziyah", 22, 800, letterSpacing="-2%")
    s.text(pc, "meifta.fauziyah@flowtask.app", 14, 500, "Text Muted")
    pill(pc, "Edit Profile", "Lavender", "Primary", 14, icon="edit", pad=(10, 18))
    stats = row(c, "Stats", gap=12)
    for ic, num, lab in (("task_alt", "48", "Completed"), ("timelapse", "12", "In Progress"), ("folder_copy", "7", "Projects")):
        b = card(stats, lab, pad=[16, 8, 16, 8], gap=6, radius=22)
        s.set(b, crossAlign="center")
        icon_tile(b, ic, 38, icon_size=20)
        s.text(b, num, 28, 800, "Primary", letterSpacing="-3%")
        s.text(b, lab, 12, 600, "Text Muted")
    ch = card(c, "Weekly Productivity", pad=22, gap=16, radius=28)
    hr = row(ch, "Head", main="spaceBetween", cross="min")
    t = col(hr, "Title", gap=2)
    s.text(t, "Weekly Productivity", 18, 800, letterSpacing="-2%")
    s.text(t, "Focus consistency index", 13, 500, "Text Muted")
    pill(hr, "+18%", "#DCFCE7", "#166534", 12, icon="trending_up", pad=(5, 10))
    chart = row(ch, "Chart", main="spaceBetween", cross="max", height=190, sizingV="fixed")
    for d, hgt, tag in (("M", 72, None), ("T", 104, None), ("W", 88, None), ("T", 140, "8 tasks"),
                        ("F", 150, "12 tasks"), ("S", 44, None), ("S", 56, None)):
        cc = col(chart, f"Day {d}", gap=8, grow=False, cross="center")
        if tag:
            pill(cc, tag, "Primary", "#FFFFFF", 10, pad=(3, 7))
        s.frame(cc, "Bar", width=34, height=hgt, cornerRadius=999, **({"fills": [GRAD_V]} if tag else {"fill": V("Lavender")}))
        s.text(cc, d, 12, 700 if tag else 600, "Primary" if tag else "Text Muted")
    for title, items in (("Account & App", [("person", "Account Settings", "chev"),
                                            ("notifications", "Notifications", "3 active"),
                                            ("dark_mode", "Appearance", "toggle"),
                                            ("label", "Categories & Tags", "chev")]),
                         ("Support & Trust", [("security", "Privacy & Security", "chev"),
                                              ("help", "Help & Support", "chev"),
                                              ("logout", "Log Out", "danger")])):
        g = col(c, title, gap=12)
        s.text(g, title.upper(), 12, 800, "Text Muted", letterSpacing="8%", padding=[0, 0, 0, 6]) if False else \
            s.text(g, title.upper(), 12, 800, "Text Muted", letterSpacing="8%")
        lc = card(g, f"{title} List", pad=[6, 18, 6, 18], gap=0, radius=28)
        for ic, lab, tr in items:
            danger = tr == "danger"
            r = row(lc, lab, gap=14, padding=[12, 0, 12, 0])
            icon_tile(r, ic, 42, "Danger Soft" if danger else "Lavender", "Danger" if danger else "Primary",
                      icon_size=20)
            s.text(r, lab, 16, 600, "Danger" if danger else "Text", sizingH="fill")
            if tr == "toggle":
                s.text(r, "Light", 13, 500, "Text Muted")
                toggle(r, False)
            elif tr == "danger":
                s.icon(r, "arrow_forward", 20, "Danger")
            else:
                if tr != "chev":
                    pill(r, tr, "Lavender", "Primary", 12, pad=(3, 10))
                s.icon(r, "chevron_right", 20, "Text Subtle")
    ft = col(c, "Footer", gap=2, cross="center", padding=[6, 0, 0, 0])
    s.text(ft, "FlowTask iOS v2.4.1 (Build 120)", 12, 600, "Text Muted")
    s.text(ft, "Crafted for tranquil focus", 12, 500, "Text Subtle")
    bottom_nav(sc, "Profile", fab=False)


def build(script, cx):
    global s
    s = script
    components(cx)
    s.add("page.setBackground", {"color": "#E9E6F2"})
    for k, fn in enumerate((onboarding, login, register, home, calendar, my_tasks, add_task, task_details, profile)):
        fn(k)
