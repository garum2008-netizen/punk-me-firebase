import assert from "node:assert/strict";
import { ANGELINA_VOICE } from "../js/angelina-voice-config.mjs";
import { resolveClip } from "../js/story/angelina-voice.mjs";

assert.equal(ANGELINA_VOICE.provider, "edge-tts");
assert.equal(ANGELINA_VOICE.candidate, "svetlana-ava");
assert.deepEqual(resolveClip(ANGELINA_VOICE, "en", "c2_welcome_play"), {
  url: "assets/audio/voice/candidates/svetlana-ava/en/c2_welcome_play.mp3",
  fallback: ""
});
assert.deepEqual(resolveClip({ provider: "espeak", candidate: "" }, "en", "angelina_idle"), {
  url: "assets/audio/voice/en/angelina_idle.wav",
  fallback: ""
});
assert.deepEqual(resolveClip({ candidate: "azure-ava" }, "da", "angelina_finale"), {
  url: "assets/audio/voice/candidates/azure-ava/da/angelina_finale.mp3",
  fallback: ""
});
assert.equal(resolveClip({ candidate: "azure-emma" }, "fr", "angelina_idle").url.includes("/ru/"), true);
console.log("voice config ok");
