/**
 * Angelina C-v2 2D host: 6 emotion bases, blink, breath, amplitude lip-sync.
 */
const CROP = { x: 172, y: 95, w: 680, h: 765 };
const CANVAS_W = 480;
const CANVAS_H = 540;
const EMOTIONS = ["neutral", "interest", "joy", "laugh", "surprise", "fear"];

let landmarks = null;
const images = {};
let canvas = null;
let ctx = null;
let root = null;
let running = false;
let t0 = 0;
let currentEmo = "neutral";
let blinkAmt = 0;
let blinkPhase = 0;
let lipOpen = 0;
let nextBlinkAt = 0;

function mapBox(box) {
  if (!box) return null;
  const [x0, y0, x1, y1] = box;
  const sx = CANVAS_W / CROP.w;
  const sy = CANVAS_H / CROP.h;
  return {
    x: (x0 - CROP.x) * sx,
    y: (y0 - CROP.y) * sy,
    w: (x1 - x0) * sx,
    h: (y1 - y0) * sy
  };
}

function mouthBox(emo) {
  const entry = landmarks?.[emo];
  if (!entry?.mouthbox) return { x: 200, y: 320, w: 80, h: 28 };
  return mapBox(entry.mouthbox) || { x: 200, y: 320, w: 80, h: 28 };
}

const SKIN_LID = { light: [201, 152, 124], shade: [184, 132, 105] };
const LASH_LINE = [50, 28, 22];

function drawBlinkOverlay(emo, c) {
  const entry = landmarks?.[emo];
  if (!entry || c <= 0.02) return;
  for (const key of ["eyeLbox", "eyeRbox"]) {
    const box = mapBox(entry[key]);
    if (!box) continue;
    const cx = box.x + box.w / 2;
    const cy = box.y + box.h / 2;
    const ax = box.w * 0.52;
    const ay = box.h * 0.55;
    const steps = 28;
    ctx.save();
    ctx.beginPath();
    ctx.rect(box.x - 3, box.y - 6, box.w + 6, box.h + 10);
    ctx.clip();
    const lidPoints = [];
    for (let i = 0; i <= steps; i++) {
      const ang = Math.PI + (Math.PI * i) / steps;
      const squash = 1 - c * 0.88;
      const px = cx + Math.cos(ang) * ax;
      const py = cy + Math.sin(ang) * ay * squash;
      lidPoints.push([px, py]);
    }
    ctx.beginPath();
    lidPoints.forEach((p, i) => (i ? ctx.lineTo(p[0], p[1]) : ctx.moveTo(p[0], p[1])));
    ctx.lineTo(box.x + box.w + 4, box.y - 8);
    ctx.lineTo(box.x - 4, box.y - 8);
    ctx.closePath();
    const g = ctx.createLinearGradient(box.x, box.y - 6, box.x, box.y + box.h);
    g.addColorStop(0, `rgb(${SKIN_LID.light.join(",")})`);
    g.addColorStop(1, `rgb(${SKIN_LID.shade.join(",")})`);
    ctx.fillStyle = g;
    ctx.globalAlpha = 0.94;
    ctx.fill();
    ctx.globalAlpha = 1;
    ctx.beginPath();
    lidPoints.forEach((p, i) => (i ? ctx.lineTo(p[0], p[1]) : ctx.moveTo(p[0], p[1])));
    ctx.strokeStyle = `rgba(${LASH_LINE.join(",")}, ${0.32 + c * 0.45})`;
    ctx.lineWidth = 0.9 + c * 1.3;
    ctx.lineJoin = "round";
    ctx.stroke();
    ctx.restore();
  }
}

function drawMouth(emo, open) {
  if (open <= 0.02) return;
  const box = mouthBox(emo);
  const cx = box.x + box.w / 2;
  const cy = box.y + box.h * 0.55;
  const rx = box.w * (0.22 + open * 0.12);
  const ry = box.h * (0.15 + open * 0.55);
  ctx.fillStyle = `rgba(28, 12, 22, ${0.35 + open * 0.45})`;
  ctx.beginPath();
  ctx.ellipse(cx, cy, rx, ry, 0, 0, Math.PI * 2);
  ctx.fill();
  ctx.strokeStyle = `rgba(80, 40, 60, ${open * 0.5})`;
  ctx.lineWidth = 1;
  ctx.stroke();
}

function drawFrame(now) {
  if (!running || !ctx) return;
  const t = (now - t0) / 1000;
  const breath = 1 + 0.012 * Math.sin(t * 2.1);
  const tilt = 0.018 * Math.sin(t * 0.73);
  const img = images[currentEmo] || images.neutral;
  if (!img) {
    requestAnimationFrame(drawFrame);
    return;
  }

  if (now >= nextBlinkAt && blinkAmt <= 0) {
    blinkPhase = 0;
    blinkAmt = 0.01;
    nextBlinkAt = now + 2200 + Math.random() * 3800;
  }
  if (blinkAmt > 0) {
    blinkPhase += 0.22;
    if (blinkPhase < 1) blinkAmt = blinkPhase;
    else if (blinkPhase < 2) blinkAmt = 2 - blinkPhase;
    else {
      blinkAmt = 0;
      blinkPhase = 0;
    }
  }

  ctx.clearRect(0, 0, CANVAS_W, CANVAS_H);
  ctx.save();
  ctx.translate(CANVAS_W / 2, CANVAS_H / 2);
  ctx.rotate(tilt);
  ctx.scale(breath, breath);
  ctx.translate(-CANVAS_W / 2, -CANVAS_H / 2);
  ctx.drawImage(img, CROP.x, CROP.y, CROP.w, CROP.h, 0, 0, CANVAS_W, CANVAS_H);
  drawBlinkOverlay(currentEmo, blinkAmt);
  drawMouth(currentEmo, lipOpen);
  ctx.restore();
  requestAnimationFrame(drawFrame);
}

function setLipFromMeter(detail) {
  const v = Number(detail?.level);
  if (Number.isFinite(v)) lipOpen = Math.max(0, Math.min(1, v));
}

function bindAudioMeter() {
  const am = window.AudioManager;
  if (!am?.addEventListener) return;
  am.addEventListener("speechMeter", e => setLipFromMeter(e.detail));
  am.addEventListener("onLineEnd", () => {
    lipOpen = 0;
  });
}

async function loadAssets() {
  const lm = await fetch("assets/characters/angelina-c-v2/landmarks_c2.json").then(r => r.json());
  landmarks = lm;
  await Promise.all(
    EMOTIONS.map(async emo => {
      const img = new Image();
      img.src = `assets/characters/angelina-c-v2/${emo}.png`;
      await img.decode();
      images[emo] = img;
    })
  );
}

export function initAngelinaC2Host() {
  if (typeof document === "undefined") return;
  root = document.getElementById("angelinaC2Host");
  canvas = document.getElementById("angelinaC2Canvas");
  if (!root || !canvas) return;
  ctx = canvas.getContext("2d");
  bindAudioMeter();
  loadAssets().then(() => {
    if (!running) {
      running = true;
      t0 = performance.now();
      nextBlinkAt = t0 + 1200;
      requestAnimationFrame(drawFrame);
    }
  }).catch(err => console.warn("Angelina C-v2 assets", err));

  window.AngelinaC2Host = {
    show() {
      root.hidden = false;
      root.classList.add("visible");
    },
    hide() {
      root.hidden = true;
      root.classList.remove("visible");
    },
    setEmotion(emo) {
      if (EMOTIONS.includes(emo)) currentEmo = emo;
      else currentEmo = "neutral";
    },
    setSubtitle(text) {
      const el = document.getElementById("angelinaC2Sub");
      if (el) el.textContent = text || "";
    }
  };
}