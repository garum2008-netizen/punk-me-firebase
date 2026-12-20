#!/usr/bin/env node
globalThis.window = {
  me: {
    chapter1: { playId: "ms-signal" },
    missingSignal: { step: "s1_phone", flags: {}, symbols: 0 },
    onboarding: { step: 8, done: true, paid: { go_street: true, city_build: true } }
  },
  saveMe() {}
};
const { reconcileTrainingPortals } = await import("../js/story/missing-signal.mjs");
const changed = reconcileTrainingPortals(window.me);
const f = window.me.missingSignal.flags;
if (!f.door_unlocked || !f.cctv_seen) {
  console.error("FAIL flags", f);
  process.exit(1);
}
console.log("PASS ms portal reconcile", { changed, f });