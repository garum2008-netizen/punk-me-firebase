#!/usr/bin/env node
/**
 * Generate Angelina C-v2 Chapter 1 guide MP3s via free edge-tts (sample1 preset).
 */
import { readFileSync, mkdirSync, existsSync } from "node:fs";
import { spawnSync } from "node:child_process";
import path from "node:path";
import { fileURLToPath } from "node:url";

const root = path.join(fileURLToPath(import.meta.url), "..", "..");
const linesPath = path.join(root, "data", "angelina-c2-lines.json");
const outBase = path.join(root, "assets", "audio", "voice", "candidates", "svetlana-ava");
const ttsPy = process.env.PUNK_TTS_PY || "/tmp/c2-handoff/punk-me-pipeline/tts.py";

const PRESET = {
  ru: { voice: "ru-RU-SvetlanaNeural", rate: "+8%", pitch: "+12Hz" },
  en: { voice: "en-US-AvaNeural", rate: "+8%", pitch: "+14Hz" }
};

const lines = JSON.parse(readFileSync(linesPath, "utf8"));
const ids = Object.keys(lines);

function ensureEdgeTts() {
  const pip = spawnSync("python3", ["-m", "pip", "install", "edge-tts", "-q"], { stdio: "inherit" });
  if (pip.status !== 0) throw new Error("pip install edge-tts failed");
}

function synth(lang, id, text) {
  const dir = path.join(outBase, lang);
  mkdirSync(dir, { recursive: true });
  const out = path.join(dir, `${id}.mp3`);
  if (existsSync(out)) {
    console.log("skip", out);
    return;
  }
  const p = PRESET[lang];
  const args = [ttsPy, p.voice, p.rate, p.pitch, text, out];
  const r = spawnSync("python3", args, { stdio: "inherit", encoding: "utf8" });
  if (r.status !== 0) throw new Error(`TTS failed ${lang}/${id}`);
  console.log("wrote", out);
}

ensureEdgeTts();
for (const id of ids) {
  const row = lines[id];
  if (row.ru) synth("ru", id, row.ru);
  if (row.en) synth("en", id, row.en);
}
console.log("done", ids.length, "lines");