/** Shared keyboard + pointer orbit state for World3D. */
const keys = {
  forward: false,
  back: false,
  left: false,
  right: false,
  shift: false,
  jump: false,
  interact: false
};
const state = {
  moveX: 0,
  moveZ: 0,
  run: false
};

let orbitCb = null;
let orbitDragging = false;
let lastX = 0;
const touch = { x: 0, z: 0, run: false, active: false };

function storyUiOpen() {
  if (typeof document === "undefined") return false;
  if (document.getElementById("storyDialog")?.classList.contains("active")) return true;
  if (document.getElementById("howToOverlay")?.classList.contains("active")) return true;
  if (document.getElementById("chapterCrawl")?.classList.contains("active")) return true;
  if (document.getElementById("chapterEnding")?.classList.contains("active")) return true;
  return !!document.querySelector(".modal.active");
}

function resetMovement() {
  state.moveX = 0;
  state.moveZ = 0;
  state.run = false;
}

export function getInputState() {
  if (storyUiOpen()) {
    resetMovement();
    keys.jump = false;
    keys.interact = false;
    return state;
  }
  const up = keys.forward;
  const down = keys.back;
  const left = keys.left;
  const right = keys.right;
  const keyX = (right ? 1 : 0) - (left ? 1 : 0);
  const keyZ = (up ? 1 : 0) - (down ? 1 : 0);
  if (keyX !== 0 || keyZ !== 0) {
    state.moveX = keyX;
    state.moveZ = keyZ;
    state.run = keys.shift;
  } else if (touch.active) {
    state.moveX = touch.x;
    state.moveZ = touch.z;
    state.run = touch.run;
  } else {
    resetMovement();
  }
  return state;
}

export function consumeJump() {
  if (!keys.jump) return false;
  keys.jump = false;
  return true;
}

export function consumeInteract() {
  if (!keys.interact) return false;
  keys.interact = false;
  return true;
}

export function initControls3D(canvas, onOrbitDelta) {
  orbitCb = onOrbitDelta;
  window.addEventListener("keydown", onKeyDown);
  window.addEventListener("keyup", onKeyUp);
  canvas.addEventListener("contextmenu", e => e.preventDefault());
  canvas.addEventListener("pointerdown", onPtrDown);
  canvas.addEventListener("pointermove", onPtrMove);
  canvas.addEventListener("pointerup", onPtrUp);
  canvas.addEventListener("pointercancel", onPtrUp);
}

function setPhysicalKey(code, down) {
  switch (code) {
    case "KeyW":
    case "ArrowUp":
      keys.forward = down;
      break;
    case "KeyS":
    case "ArrowDown":
      keys.back = down;
      break;
    case "KeyA":
    case "ArrowLeft":
      keys.left = down;
      break;
    case "KeyD":
    case "ArrowRight":
      keys.right = down;
      break;
    case "ShiftLeft":
    case "ShiftRight":
      keys.shift = down;
      break;
    case "Space":
      if (down) keys.jump = true;
      break;
    case "KeyE":
      if (down) keys.interact = true;
      break;
    default:
      break;
  }
}

/** Physical key positions (KeyW, KeyE, …) — layout-independent EN/RU/DA. */
export function applyKeyDown(e) {
  if (e.repeat) return;
  if (e.target?.matches?.("input, textarea, select")) return;
  if (storyUiOpen()) return;
  if (e.code && e.code !== "Unidentified") {
    setPhysicalKey(e.code, true);
    if (e.code === "Space") e.preventDefault();
    return;
  }
  const k = e.key?.toLowerCase?.() || "";
  if (k === "w") keys.forward = true;
  if (k === "s") keys.back = true;
  if (k === "a") keys.left = true;
  if (k === "d") keys.right = true;
  if (e.key === "Shift") keys.shift = true;
  if (e.key === " ") {
    keys.jump = true;
    e.preventDefault();
  }
  if (k === "e") keys.interact = true;
}

export function applyKeyUp(e) {
  if (e.code && e.code !== "Unidentified") {
    setPhysicalKey(e.code, false);
    return;
  }
  const k = e.key?.toLowerCase?.() || "";
  if (k === "w") keys.forward = false;
  if (k === "s") keys.back = false;
  if (k === "a") keys.left = false;
  if (k === "d") keys.right = false;
  if (e.key === "Shift") keys.shift = false;
}

function onKeyDown(e) {
  applyKeyDown(e);
}

function onKeyUp(e) {
  applyKeyUp(e);
}

function onPtrDown(e) {
  if (e.button === 2 || e.button === 1 || e.altKey) {
    orbitDragging = true;
    lastX = e.clientX;
    e.target.setPointerCapture?.(e.pointerId);
  }
}

function onPtrMove(e) {
  if (!orbitDragging || !orbitCb) return;
  const dx = e.clientX - lastX;
  lastX = e.clientX;
  orbitCb(-dx * 0.006);
}

function onPtrUp() {
  orbitDragging = false;
}

/** Touch layer fills move/run (joystick). */
export function setTouchMove(x, z, run) {
  touch.x = x;
  touch.z = z;
  touch.run = !!run;
  touch.active = Math.hypot(x, z) > 0.05;
}

export function touchJump() {
  keys.jump = true;
}

export function touchInteract() {
  keys.interact = true;
}

/** Test hook: simulated Russian layout — Cyrillic labels on WASD/E physical keys. */
export function __testPhysicalKeysSnapshot() {
  return {
    forward: keys.forward,
    back: keys.back,
    left: keys.left,
    right: keys.right,
    interact: keys.interact
  };
}
