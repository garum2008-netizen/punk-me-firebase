#!/usr/bin/env python3
"""Angelina C-v2 layered 2D host rig (local, $0).
Layers per frame: emotion base (6 aligned matte bases with own brows/eyes/hand pose)
 -> lip-sync mouth (Rhubarb A-H/X visemes, procedurally painted on an inpainted mouthless face)
 -> eyelids (blink) -> mesh warps: head tilt/nod around neck pivot, hand-gesture local warps, breathing
 -> card (background, border, name tag). Emotion changes dissolve over 4 frames on the opaque card."""
import json, math, os, numpy as np, cv2
from PIL import Image, ImageDraw, ImageFilter, ImageFont
HERE = os.path.dirname(os.path.abspath(__file__))
EMOS = ["neutral", "interest", "surprise", "fear", "joy", "laugh"]
EYE_D = 112.0; EYE_MID = np.array([512.0, 330.0]); PIVOT = np.array([512.0, 505.0])
CROP = (172, 95, 852, 860)            # x0,y0,x1,y1 in aligned canvas -> card art area
FONT = "/usr/share/fonts/truetype/sand-box/google/Inter/Inter-VariableFont_opsz,wght.ttf"
# viseme table: w,h (fraction of mouth width), upper teeth, lower teeth, tongue, roundness
VIS = {"A": None, "X": None,
       "B": (0.66, 0.11, 1, 1, 0, 0.0), "C": (0.72, 0.24, 1, 0, 0, 0.1), "D": (0.78, 0.40, 1, 0, 1, 0.1),
       "E": (0.50, 0.30, 0.6, 0, 0, 0.7), "F": (0.34, 0.18, 0, 0, 0, 1.0), "G": (0.64, 0.13, 1, 0, 0, 0.0),
       "H": (0.68, 0.26, 1, 0, 2, 0.1)}
OPEN = {"A": 0, "X": 0, "B": 0.25, "C": 0.55, "D": 1.0, "E": 0.7, "F": 0.35, "G": 0.25, "H": 0.6}

def _sim(src_pts, dst_pts):
    m, _ = cv2.estimateAffinePartial2D(np.float32(src_pts), np.float32(dst_pts)); return m

class Rig:
    def __init__(self, assets=f"{HERE}/assets_c2", lm=f"{HERE}/landmarks_c2.json", card=(480, 540)):
        L = json.load(open(lm)); self.card = card; self.st = {}
        for e in EMOS:
            d = L[e]; img = np.array(Image.open(f"{assets}/{e}.png").convert("RGBA")).astype(np.float32)
            eL, eR = np.array(d["eyeL"], float), np.array(d["eyeR"], float)
            s = EYE_D / np.linalg.norm(eR - eL); mid = (eL + eR) / 2
            M = np.float32([[s, 0, EYE_MID[0] - s * mid[0]], [0, s, EYE_MID[1] - s * mid[1]]])
            A = cv2.warpAffine(img, M, (1024, 1024), flags=cv2.INTER_CUBIC, borderValue=(0, 0, 0, 0))
            tp = lambda p: (M[:, :2] @ np.array(p, float) + M[:, 2])
            tb = lambda b: None if b is None else np.r_[tp(b[:2]), tp(b[2:])]
            st = dict(img=A, M=M, s=s, mouth=tp(d["mouth"]), mbox=tb(d["mouthbox"]), eLb=tb(d["eyeLbox"]), eRb=tb(d["eyeRbox"]),
                      smile=d["smile"], openbase=d.get("open_mouth_base", False),
                      hands=[(tp(h[:2]), h[2] * s, h[3]) for h in d["hands"]],
                      tilt=math.degrees(math.atan2(*(tp(d["eyeR"]) - tp(d["eyeL"]))[::-1])))
            rgb = np.clip(A[..., :3], 0, 255).astype(np.uint8); mb = st["mbox"]
            # lip colour + mouthless face (inpaint the closed lips)
            x0, y0, x1, y1 = mb.astype(int)
            lips = rgb[y0:y1, x0:x1].reshape(-1, 3); st["lip"] = tuple(int(v) for v in np.median(lips[lips[:, 0] > 120], 0)) if len(lips) else (200, 110, 110)
            if not st["openbase"]:
                mask = np.zeros(rgb.shape[:2], np.uint8)
                cx, cy = (mb[:2] + mb[2:]) / 2; ax, ay = (mb[2:] - mb[:2]) / 2
                cv2.ellipse(mask, (int(cx), int(cy)), (int(ax * 1.15) + 3, int(ay * 1.35) + 3), st["tilt"], 0, 360, 255, -1)
                inp = cv2.inpaint(cv2.cvtColor(rgb, cv2.COLOR_RGB2BGR), mask, 9, cv2.INPAINT_TELEA)
                inp = cv2.cvtColor(inp, cv2.COLOR_BGR2RGB).astype(np.float32)
                soft = cv2.GaussianBlur(mask.astype(np.float32) / 255, (0, 0), 2.5)[..., None]
                st["mouthless"] = np.dstack([rgb * (1 - soft) + inp * soft, A[..., 3]])
            # skin sample for eyelids: cheek patch under each eye
            st["skin"] = []
            for b in (st["eLb"], st["eRb"]):
                if b is None: st["skin"].append(None); continue
                h = b[3] - b[1]; px = rgb[int(b[3] + h * 0.35):int(b[3] + h * 0.75), int(b[0] + (b[2]-b[0]) * .25):int(b[2] - (b[2]-b[0]) * .25)]
                st["skin"].append(np.median(px.reshape(-1, 3), 0))
            self._eye_prep(st) if st["eLb"] is not None else None
            self.st[e] = st
        self.bg = self._background()

    # ---------- layers
    def _mouth(self, im, st, vis, t):
        if st["openbase"]:   # laugh base: jaw bounce = vertical stretch of the open mouth
            o = OPEN.get(vis, 0); return self._jaw(im, st, 0.82 + 0.3 * o)
        if VIS.get(vis) is None: return st["img"] if im is None else im
        base = st["mouthless"].copy() if im is None else im
        w, h, ut, lt, tongue, rnd = VIS[vis]; mb = st["mbox"]; W = (mb[2] - mb[0])
        S = 4; pw, ph = int(W * 1.6 * S), int(W * 1.1 * S)
        P = Image.new("RGBA", (pw, ph), (0, 0, 0, 0)); d = ImageDraw.Draw(P)
        cx, cy = pw / 2, ph * 0.42; mw, mh = W * w * S / 2, max(W * h * S / 2, 1.5 * S)
        sm = st["smile"] * W * 0.06 * S
        def shape(gx, gy, up_k=0.55):
            pts = []
            for i in range(41):
                a = math.pi * i / 40; x = -math.cos(a)
                ry = gy * up_k * (math.sin(a) ** (0.6 + 0.6 * (1 - rnd))); pts.append((cx + gx * x, cy - ry - sm * (1 - abs(x)) * 0.0 + sm * abs(x) ** 3 * -1))
            for i in range(41):
                a = math.pi * i / 40; x = math.cos(a)
                ry = gy * (math.sin(a) ** (0.5 + 0.5 * (1 - rnd))); pts.append((cx + gx * x, cy + ry - sm * abs(x) ** 3))
            return pts
        lipc = st["lip"]; lt_ = W * 0.095 * S
        d.polygon(shape(mw + lt_ * 0.6, mh + lt_), fill=lipc + (255,))
        inner = shape(mw, mh)
        mask = Image.new("L", (pw, ph), 0); ImageDraw.Draw(mask).polygon(inner, fill=255)
        I = Image.new("RGBA", (pw, ph), (70, 18, 26, 255)); di = ImageDraw.Draw(I)
        if tongue: di.ellipse((cx - mw * 0.6, cy + mh * (0.15 if tongue == 1 else -0.25), cx + mw * 0.6, cy + mh * 1.4), fill=(196, 92, 104, 255))
        if ut: di.rectangle((cx - mw * 0.75 * ut, cy - mh * 1.2, cx + mw * 0.75 * ut, cy - mh * 0.55 + (mh * 0.25 if vis == "G" else 0)), fill=(246, 240, 234, 255))
        if lt: di.rectangle((cx - mw * 0.6, cy + mh * 0.6, cx + mw * 0.6, cy + mh * 1.3), fill=(236, 228, 222, 255))
        P.paste(I, (0, 0), mask)
        # lip highlight on lower lip
        d.arc((cx - mw * 0.5, cy + mh * 0.6, cx + mw * 0.5, cy + mh + lt_ * 0.9), 20, 160, fill=tuple(min(255, c + 35) for c in lipc) + (150,), width=int(1.2 * S))
        P = P.filter(ImageFilter.GaussianBlur(S * 0.55)).rotate(-st["tilt"], resample=Image.BICUBIC)
        P = P.resize((pw // S, ph // S), Image.LANCZOS)
        pa = np.array(P).astype(np.float32); x0 = int(st["mouth"][0] - pa.shape[1] / 2); y0 = int(st["mouth"][1] - (mb[3]-mb[1]) * 0.15 - pa.shape[0] * 0.42)
        out = base.copy(); reg = out[y0:y0 + pa.shape[0], x0:x0 + pa.shape[1]]; a = pa[..., 3:4] / 255
        reg[..., :3] = reg[..., :3] * (1 - a) + pa[..., :3] * a; return out

    def _jaw(self, im, st, k):
        base = st["img"].copy() if im is None else im; mb = st["mbox"]
        cx, cy = (mb[0] + mb[2]) / 2, mb[1]; H, W = base.shape[:2]
        yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
        r = (mb[2] - mb[0]) * 0.9; wgt = np.exp(-(((xx - cx) / r) ** 2 + ((yy - (mb[1] + mb[3]) / 2) / (r * 0.8)) ** 2))
        sy = cy + (yy - cy) / (1 + (k - 1) * wgt); return cv2.remap(base, xx, sy.astype(np.float32), cv2.INTER_LINEAR)

    def _eye_prep(self, st):
        """segment each eye (sclera/iris/lashes) and pre-inpaint the skin under it -> natural eyelid texture."""
        rgb = np.clip(st["img"][..., :3], 0, 255).astype(np.uint8); H, W = rgb.shape[:2]
        full = np.zeros((H, W), np.uint8); st["eyes"] = []
        for b, skin in zip((st["eLb"], st["eRb"]), st["skin"]):
            if b is None: continue
            x0, y0, x1, y1 = b; w, h = x1 - x0, y1 - y0
            X0, Y0, X1, Y1 = int(x0 - w * .15), int(y0 - h * .35), int(x1 + w * .15), int(y1 + h * .25)
            reg = rgb[Y0:Y1, X0:X1].astype(np.float32)
            dist = np.linalg.norm(reg - skin[None, None], axis=2)
            m = ((dist > 42) | (reg.mean(2) < 95)).astype(np.uint8)
            ell = np.zeros_like(m); cv2.ellipse(ell, (int((x0 + x1) / 2 - X0), int((y0 + y1) / 2 - Y0)), (int(w * .66), int(h * .85)), st["tilt"], 0, 360, 1, -1)
            m = m & ell; m = cv2.morphologyEx(m, cv2.MORPH_CLOSE, np.ones((5, 5), np.uint8))
            n, lab, stats, _ = cv2.connectedComponentsWithStats(m)
            if n > 1: k = 1 + np.argmax(stats[1:, cv2.CC_STAT_AREA]); m = (lab == k).astype(np.uint8)
            cnts, _ = cv2.findContours(m, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE); m2 = np.zeros_like(m); cv2.drawContours(m2, cnts, -1, 1, -1); m = m2
            cols = np.where(m.sum(0) > 2)[0]; top = np.full(m.shape[1], -1.0); bot = np.full(m.shape[1], -1.0)
            tt = np.array([np.where(m[:, c])[0].min() for c in cols], float); bb = np.array([np.where(m[:, c])[0].max() for c in cols], float)
            # smooth parametric lid curves (quadratic fit) -> clean lash line
            pt = np.polyfit(cols, tt, 2); pb = np.polyfit(cols, bb, 2)
            c0, c1 = cols.min() + 1, cols.max() - 1; cc = np.arange(c0, c1 + 1)
            top[cc] = np.polyval(pt, cc); bot[cc] = np.minimum(np.polyval(pb, cc), bb.max())
            full[Y0:Y1, X0:X1] |= m
            # lid colour: cheek skin under the eye, slightly darker/warmer (eyelids sit in soft shadow)
            # lid colour: nose-bridge skin between the eyes (same light as the lids, no cheek blush), slightly shaded
            bx = (st["eLb"][2] + st["eRb"][0]) / 2; by = (st["eLb"][1] + st["eLb"][3] + st["eRb"][1] + st["eRb"][3]) / 4
            bridge = np.median(rgb[int(by - 6):int(by + 6), int(bx - 5):int(bx + 5)].reshape(-1, 3), 0)
            st["eyes"].append(dict(box=(X0, Y0, X1, Y1), m=m, top=top, bot=bot, skin=(bridge * 0.94).astype(np.float32)))
        dil = cv2.dilate(full * 255, np.ones((13, 13), np.uint8))
        inp = cv2.inpaint(cv2.cvtColor(rgb, cv2.COLOR_RGB2BGR), dil, 15, cv2.INPAINT_NS)
        inp = cv2.cvtColor(inp, cv2.COLOR_BGR2RGB).astype(np.float32)
        bl = cv2.GaussianBlur(inp, (0, 0), 3.0); k = (cv2.GaussianBlur(dil.astype(np.float32) / 255, (0, 0), 2)[..., None])
        st["lidskin"] = inp * (1 - k) + bl * k

    def _lids(self, im, st, c):
        """eyelid = inpainted skin of this face swept down over an ellipse fitted to the eye box; lash line on the lid edge."""
        if c <= 0.02 or not st.get("eyes"): return im
        out = im.copy()
        for E, b in zip(st["eyes"], (st["eLb"], st["eRb"])):
            X0, Y0, X1, Y1 = E["box"]; m = E["m"]; hh, ww = m.shape
            cx, cy = (b[0] + b[2]) / 2 - X0, (b[1] + b[3]) / 2 - Y0; ax, ay = (b[2] - b[0]) / 2 * 1.08, (b[3] - b[1]) / 2 * 1.15
            th = np.deg2rad(st["tilt"]); xs = np.arange(ww, dtype=np.float32)
            # ellipse top/bottom per column (small tilt: shift by slope)
            u = (xs - cx) / ax; inside = np.abs(u) < 1; r = np.sqrt(np.clip(1 - u ** 2, 0, 1)) * ay
            slope = np.tan(th) * (xs - cx); top = cy - r + slope; bot = cy + r * 0.85 + slope
            lid = top + (bot - top) * c
            yy = np.arange(hh, dtype=np.float32)[:, None]
            feather = np.clip((yy - (top[None] - 9)) / 7.0, 0, 1)
            hfade = np.clip((1 - np.abs(u)) / 0.18, 0, 1)[None]
            cover = (feather * hfade * ((yy <= lid[None]) & inside[None])).astype(np.float32)
            if c > 0.6:  # hide upper lashes outside the ellipse when closed
                cover = np.maximum(cover, ((m > 0) & (yy < lid[None] - 1)).astype(np.float32) * (c - 0.6) / 0.4)
            cover = cv2.GaussianBlur(cover, (0, 0), 1.4)[..., None]
            reg = out[Y0:Y1, X0:X1]; sk = np.broadcast_to(E["skin"][None, None], reg[..., :3].shape)
            rel = np.clip((yy - top[None]) / np.maximum(lid[None] - top[None], 1), 0, 1)
            shade = 0.95 + 0.09 * np.sin(np.pi * np.clip(rel * 0.8 + 0.1, 0, 1))      # convex lid: lighter in the middle
            reg[..., :3] = reg[..., :3] * (1 - cover) + (sk * shade[..., None]) * cover
            S = 4; P = Image.new("RGBA", (ww * S, hh * S), (0, 0, 0, 0)); d = ImageDraw.Draw(P)
            idx = np.where(inside)[0]; pts = [(x * S, (lid[x] + 0.5) * S) for x in idx[::2]]
            alpha = int(255 * min(1, 0.35 + c)); wid = 1.6 + 1.4 * c
            d.line(pts, fill=(32, 18, 16, alpha), width=int(wid * S), joint="curve")
            if c > 0.7:  # a few lashes at the outer corner
                ox = idx[-1] if E["box"][0] > st["mouth"][0] - 5 else idx[0]; sgn = 1 if ox == idx[-1] else -1
                d.line([(ox * S, lid[ox] * S), ((ox + sgn * 5) * S, (lid[ox] - 3) * S)], fill=(32, 18, 16, alpha), width=int(1.6 * S))
            P = P.filter(ImageFilter.GaussianBlur(S * 0.4)).resize((ww, hh), Image.LANCZOS)
            pa = np.array(P).astype(np.float32); a = pa[..., 3:4] / 255; reg[..., :3] = reg[..., :3] * (1 - a) + pa[..., :3] * a
        return out

    def _warp(self, im, st, t, head_deg, head_dy, breath, hand_amp):
        H, W = im.shape[:2]; yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
        wgt = np.clip((PIVOT[1] + 25 - yy) / 90.0, 0, 1)      # 1 above neck, 0 on body
        th = np.deg2rad(head_deg) * wgt; c, s = np.cos(th), np.sin(th)
        dx, dy = xx - PIVOT[0], yy - PIVOT[1]
        sx = PIVOT[0] + c * dx + s * dy; sy = PIVOT[1] - s * dx + c * dy - head_dy * wgt
        sy = 915 - (915 - sy) / (1 + breath)                      # breathing: tiny vertical stretch from the waist
        for (p, r, kind) in st["hands"]:
            f = {"tap": (0, -4 * abs(math.sin(2 * math.pi * 1.4 * t))), "shake": (5 * math.sin(2 * math.pi * 5.5 * t), 2 * math.sin(2 * math.pi * 3 * t)),
                 "tremble": (2 * math.sin(2 * math.pi * 9 * t), 1.5 * math.sin(2 * math.pi * 7 * t)), "pump": (0, -16 * abs(math.sin(2 * math.pi * 1.5 * t))),
                 "wave": (9 * math.sin(2 * math.pi * 1.8 * t), -3 * abs(math.sin(2 * math.pi * 1.8 * t))), "bob": (0, 3 * math.sin(2 * math.pi * 2.4 * t))}[kind]
            g = np.exp(-(((xx - p[0]) ** 2 + (yy - p[1]) ** 2) / (2 * (r * 0.75) ** 2))) * hand_amp
            sx -= f[0] * g; sy -= f[1] * g
        return cv2.remap(im, sx.astype(np.float32), sy.astype(np.float32), cv2.INTER_LINEAR, borderValue=(0, 0, 0, 0))

    def _background(self):
        W, H = CROP[2] - CROP[0], CROP[3] - CROP[1]; yy, xx = np.mgrid[0:H, 0:W]
        g = (yy / H)[..., None]; bg = (1 - g) * np.array([44, 22, 74]) + g * np.array([20, 10, 34])
        rng = np.random.default_rng(13); r = np.exp(-(((xx - W * 0.75) / (W * .5)) ** 2 + ((yy - H * .2) / (H * .4)) ** 2))[..., None]
        bg = bg + r * np.array([60, 10, 50])
        for _ in range(40):
            x, y = rng.integers(0, W), rng.integers(0, int(H * 0.7)); bg[max(0, y - 1):y + 2, max(0, x - 1):x + 2] += 70 * rng.random()
        return np.clip(bg, 0, 255).astype(np.float32)

    # ---------- frame
    def pose(self, emo, t, vis, lid, head_deg, head_dy, breath, hand_amp=1.0):
        st = self.st[emo]
        im = None if st["openbase"] else (st["mouthless"] if VIS.get(vis) is not None else st["img"])
        im = self._mouth(None if st["openbase"] else im.copy(), st, vis, t)
        im = self._lids(im, st, lid)
        return self._warp(im, st, t, head_deg, head_dy, breath, hand_amp)

    def card_frame(self, art, talking, label="АНГЕЛИНА", tag="AI-персонаж"):
        x0, y0, x1, y1 = CROP; a = art[y0:y1, x0:x1]; al = a[..., 3:4] / 255
        comp = self.bg * (1 - al) + a[..., :3] * al
        img = Image.fromarray(np.clip(comp, 0, 255).astype(np.uint8)).resize(self.card, Image.LANCZOS).convert("RGBA")
        W, H = self.card; out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        m = Image.new("L", (W, H), 0); ImageDraw.Draw(m).rounded_rectangle((0, 0, W - 1, H - 1), 26, fill=255)
        out.paste(img, (0, 0), m); d = ImageDraw.Draw(out)
        d.rounded_rectangle((0, 0, W - 1, H - 1), 26, outline=(236, 72, 153, 255) if talking else (150, 120, 190, 255), width=5)
        f = ImageFont.truetype(FONT, 26)
        try: f.set_variation_by_axes([24, 750])
        except Exception: pass
        tw = d.textlength(label, font=f); d.rounded_rectangle((16, H - 56, 16 + tw + 28, H - 16), 14, fill=(236, 72, 153, 235))
        d.text((30, H - 52), label, font=f, fill=(255, 255, 255, 255))
        if tag:
            f2 = ImageFont.truetype(FONT, 17); w2 = d.textlength(tag, font=f2)
            d.rounded_rectangle((W - w2 - 40, H - 46, W - 16, H - 20), 10, fill=(20, 12, 30, 200)); d.text((W - w2 - 28, H - 44), tag, font=f2, fill=(230, 220, 240, 255))
        return out
