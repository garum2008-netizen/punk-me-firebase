#!/usr/bin/env node
/**
 * Physical KeyW/KeyE work when KeyboardEvent.key is Cyrillic (RU layout).
 */
import { applyKeyDown, applyKeyUp, getInputState, __testPhysicalKeysSnapshot } from "../js/controls-3d.mjs";

function synth(type, init) {
  const e = { repeat: false, target: null, preventDefault() {}, ...init };
  if (type === "down") applyKeyDown(e);
  else applyKeyUp(e);
}

synth("down", { code: "KeyW", key: "ц" });
let snap = __testPhysicalKeysSnapshot();
if (!snap.forward) {
  console.error("FAIL KeyW/ц forward", snap);
  process.exit(1);
}
synth("up", { code: "KeyW", key: "ц" });

synth("down", { code: "KeyE", key: "у" });
snap = __testPhysicalKeysSnapshot();
if (!snap.interact) {
  console.error("FAIL KeyE interact", snap);
  process.exit(1);
}

synth("down", { code: "KeyD", key: "в" });
synth("down", { code: "KeyS", key: "ы" });
const move = getInputState();
if (move.moveX !== 1 || move.moveZ !== -1) {
  console.error("FAIL WASD physical combo", move);
  process.exit(1);
}

console.log("controls physical keys OK");