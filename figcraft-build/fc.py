"""Tiny helper to emit FigCraft command scripts (figcraft-cli run)."""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ICONS = ROOT / "stitch" / "icons"
IMG = ROOT / "stitch" / "img"

FONT = "Plus Jakarta Sans"

# Design tokens taken from the Stitch tailwind config (FlowTask)
COLORS = {
    "Primary": "#4B45B2",
    "Primary Dark": "#332B9A",
    "Primary Soft": "#6C63E0",
    "Background": "#FCF8FF",
    "Surface": "#FFFFFF",
    "Lavender": "#EFECFF",
    "Lavender Strong": "#E3DFFF",
    "Lavender Low": "#F5F2FF",
    "Text": "#1A1A29",
    "Text Muted": "#474553",
    "Text Subtle": "#777584",
    "Outline": "#C8C4D5",
    "Success": "#22C55E",
    "Danger": "#BA1A1A",
    "Danger Soft": "#FFDAD6",
    "Warning": "#F59E0B",
}

SHADOW_CARD = {"type": "dropShadow", "color": "#4B45B20F", "offset": [0, 8], "radius": 24}
SHADOW_SOFT = {"type": "dropShadow", "color": "#4B45B21F", "offset": [0, 4], "radius": 12}
SHADOW_FAB = {"type": "dropShadow", "color": "#4B45B259", "offset": [0, 10], "radius": 24}
GRAD = {"type": "linearGradient", "stops": ["#4B45B2", "#6C63E0"]}


def V(name):
    """Bind to a colour variable."""
    return {"$var": name}


# ---------------------------------------------------------------- icons
_TOK = re.compile(r"[MmLlHhVvCcSsQqTtAaZz]|-?\d*\.?\d+(?:e-?\d+)?")
_ARITY = {"m": 2, "l": 2, "h": 1, "v": 1, "c": 6, "s": 4, "q": 4, "t": 2, "a": 7, "z": 0}


def _fmt(n):
    s = f"{n:.3f}".rstrip("0").rstrip(".")
    return s if s not in ("", "-0") else "0"


def icon_path(name, size=24):
    """Material Symbols path (viewBox 0 -960 960 960) -> absolute path in a size x size box.

    Every command is rewritten as an absolute M/L/C/Q/A/Z so no shorthand (H, V, S, T)
    or relative command reaches the renderer.
    """
    svg = (ICONS / f"{name}.svg").read_text(encoding="utf-8")
    d = " ".join(re.findall(r'\sd="([^"]+)"', svg))
    k = size / 960.0
    X = lambda x: x * k
    Y = lambda y: (y + 960) * k
    toks = _TOK.findall(d)
    out = []
    cx = cy = sx = sy = 0.0          # current point, subpath start
    lcx = lcy = None                  # last control point (for S/T reflection)
    last = ""
    i, cmd = 0, None
    while i < len(toks):
        if toks[i].isalpha():
            cmd = toks[i]
            i += 1
            if cmd in "zZ":
                out.append("Z")
                cx, cy = sx, sy
                lcx = lcy = None
                last = "z"
                continue
        n = _ARITY[cmd.lower()]
        a = [float(x) for x in toks[i:i + n]]
        i += n
        rel = cmd.islower()
        c = cmd.lower()
        ox, oy = (cx, cy) if rel else (0.0, 0.0)
        if c == "m":
            cx, cy = a[0] + ox, a[1] + oy
            sx, sy = cx, cy
            out.append(f"M {_fmt(X(cx))} {_fmt(Y(cy))}")
            cmd = "l" if rel else "L"
            lcx = lcy = None
        elif c in "lhv":
            if c == "l":
                cx, cy = a[0] + ox, a[1] + oy
            elif c == "h":
                cx = a[0] + (cx if rel else 0.0)
            else:
                cy = a[0] + (cy if rel else 0.0)
            out.append(f"L {_fmt(X(cx))} {_fmt(Y(cy))}")
            lcx = lcy = None
        elif c in "cs":
            if c == "c":
                x1, y1, x2, y2, x, y = a[0] + ox, a[1] + oy, a[2] + ox, a[3] + oy, a[4] + ox, a[5] + oy
            else:
                x1, y1 = (2 * cx - lcx, 2 * cy - lcy) if last in "cs" and lcx is not None else (cx, cy)
                x2, y2, x, y = a[0] + ox, a[1] + oy, a[2] + ox, a[3] + oy
            out.append(f"C {_fmt(X(x1))} {_fmt(Y(y1))} {_fmt(X(x2))} {_fmt(Y(y2))} {_fmt(X(x))} {_fmt(Y(y))}")
            lcx, lcy, cx, cy = x2, y2, x, y
        elif c in "qt":
            if c == "q":
                x1, y1, x, y = a[0] + ox, a[1] + oy, a[2] + ox, a[3] + oy
            else:
                x1, y1 = (2 * cx - lcx, 2 * cy - lcy) if last in "qt" and lcx is not None else (cx, cy)
                x, y = a[0] + ox, a[1] + oy
            out.append(f"Q {_fmt(X(x1))} {_fmt(Y(y1))} {_fmt(X(x))} {_fmt(Y(y))}")
            lcx, lcy, cx, cy = x1, y1, x, y
        elif c == "a":
            x, y = a[5] + ox, a[6] + oy
            out.append(f"A {_fmt(a[0] * k)} {_fmt(a[1] * k)} {_fmt(a[2])} {int(a[3])} {int(a[4])} {_fmt(X(x))} {_fmt(Y(y))}")
            cx, cy = x, y
            lcx = lcy = None
        last = c
    return " ".join(out)


# ---------------------------------------------------------------- script
class Script:
    def __init__(self):
        self.steps = []
        self.n = 0

    def ref(self, name, field=None):
        r = {"$ref": name}
        if field:
            r["field"] = field
        return r

    def add(self, command, params=None, as_=None):
        step = {"command": command, "params": params or {}}
        if as_ is None:
            self.n += 1
            as_ = f"s{self.n}"
        step["as"] = as_
        self.steps.append(step)
        return as_

    # -- nodes
    def node(self, type_, parent=None, name=None, props=None, as_=None, **kw):
        p = {"type": type_, "select": False}
        if parent:
            p["parent"] = self.ref(parent)
        if name:
            p["name"] = name
        if props:
            p["props"] = props
        p.update(kw)
        return self.add("node.create", p, as_)

    def frame(self, parent=None, name=None, as_=None, **props):
        kw = {}
        for k in ("width", "height", "x", "y"):
            if k in props:
                kw[k] = props.pop(k)
        props.setdefault("fill", "none")
        props.setdefault("clip", False)   # FigCraft frames clip by default; keep shadows visible
        return self.node("frame", parent, name, props, as_, **kw)

    def text(self, parent, text, size=14, weight=500, color="Text", name=None, as_=None, **props):
        props = {
            "fontFamily": FONT,
            "fontWeight": weight,
            "fontSize": size,
            "fill": V(color) if color in COLORS else color,
            **props,
        }
        return self.node("text", parent, name or text[:30], props, as_, text=text)

    def icon(self, parent, name, size=24, color="Text", as_=None, **props):
        box = self.frame(parent, f"icon/{name}", as_=as_, width=size, height=size, **props)
        fill = V(color) if color in COLORS else color
        self.node("vector", box, name, {"fill": fill, "stroke": "none"}, path=icon_path(name, size))
        return box

    def set(self, target, **props):
        ids = [self.ref(t) if isinstance(t, str) else t for t in (target if isinstance(target, list) else [target])]
        return self.add("node.set", {"ids": ids, **props})

    def find(self, root, name):
        """Find a layer by name inside root; returns a ref to its first id."""
        a = self.add("node.find", {"root": self.ref(root), "name": name, "limit": 1})
        return self.ref(a, "ids/0")

    def image(self, target_ref, file, mode="fill"):
        return self.add("image.place", {"target": target_ref, "path": str(IMG / file), "mode": mode})

    def component(self, node_ref):
        return self.add("component.create", {"ids": [self.ref(node_ref)]})

    def text_prop(self, comp, name, layer):
        return self.add("component.addProperty", {"id": self.ref(comp), "name": name, "type": "text", "layer": self.ref(layer)})

    def bool_prop(self, comp, name, layer, default=True):
        return self.add("component.addProperty", {"id": self.ref(comp), "name": name, "type": "boolean", "layer": self.ref(layer), "default": default})

    def instance(self, comp, parent=None, as_=None, props=None, x=None, y=None):
        p = {"component": self.ref(comp)}
        if parent:
            p["parent"] = self.ref(parent)
        if x is not None:
            p["x"] = x
        if y is not None:
            p["y"] = y
        a = self.add("instance.create", p, as_)
        if props:
            self.add("instance.setProperties", {"ids": [self.ref(a)], "properties": props})
        return a

    def dump(self, path):
        Path(path).write_text(json.dumps(self.steps, indent=0), encoding="utf-8")
        return len(self.steps)
