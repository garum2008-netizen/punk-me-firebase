#!/usr/bin/env node
/** Sanity: procedural SFX map harsh types away from square/sawtooth. */
import { readFileSync } from "node:fs";

const story = readFileSync("js/story/story-engine.mjs", "utf8");
if (/type:\s*"(square|sawtooth)"/.test(story)) {
  console.error("FAIL story SFX still uses square/sawtooth");
  process.exit(1);
}
const life = readFileSync("js/life.js", "utf8");
if (/type:\s*"square"/.test(life)) {
  console.error("FAIL life bark still uses square");
  process.exit(1);
}
const mgr = readFileSync("js/audio-manager.mjs", "utf8");
const slotChunk = mgr.split("async function startMusicOnSlot")[1]?.split("async function")[0] || "";
if (slotChunk.includes("missing-signal-music")) {
  console.error("FAIL missing-signal still routed through location music slot");
  process.exit(1);
}
if (!mgr.includes("createBiquadFilter") || !/AMBIENT_SLOT_GAIN/.test(mgr) || !/MUSIC_HPF_HZ/.test(mgr)) {
  console.error("FAIL audio manager missing HPF / ambient gains");
  process.exit(1);
}
console.log("PASS audio tone gate");