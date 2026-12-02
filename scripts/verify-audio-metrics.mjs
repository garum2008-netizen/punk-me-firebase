#!/usr/bin/env node
import fs from "node:fs";
import path from "node:path";
import { analyzeAudioMetrics } from "./capture-page-audio.mjs";

const target = process.argv[2] || process.env.CH1_AUDIO_FILE;
if (!target || !fs.existsSync(target)) {
  console.error("Usage: node scripts/verify-audio-metrics.mjs <path/to/file.mp4>");
  process.exit(2);
}

const m = analyzeAudioMetrics(target);
const nulls = ["peakDb", "clipCount", "eburPeakLufs", "band65_150RmsDb", "meanDb", "rmsDb"]
  .filter(k => m[k] == null || Number.isNaN(m[k]));
const humOk = m.band65_150RmsDb < -38 || m.band65_150RmsDb <= m.meanDb - 6;
const clipOk = m.clipCount === 0;
const peakOk = m.peakDb < -1;
const loudOk = m.meanDb >= -45 && m.meanDb <= -12;
const pass = !nulls.length && humOk && clipOk && peakOk && loudOk;
console.log(JSON.stringify({
  file: path.resolve(target),
  ...m,
  metricsComplete: nulls.length === 0,
  nullFields: nulls,
  humOk,
  clipOk,
  peakOk,
  loudOk,
  pass
}, null, 2));
process.exit(pass ? 0 : 1);