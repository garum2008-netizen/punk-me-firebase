#!/usr/bin/env node
/**
 * Objective audio QA for captured Chapter 1 MP4s (astats, ebur128, 65–150 Hz band).
 */
import fs from "node:fs";
import path from "node:path";
import { analyzeAudioMetrics } from "./capture-page-audio.mjs";

const target = process.argv[2] || process.env.CH1_AUDIO_FILE;
if (!target || !fs.existsSync(target)) {
  console.error("Usage: node scripts/verify-audio-metrics.mjs <path/to/file.mp4>");
  process.exit(2);
}

const m = analyzeAudioMetrics(target);
const humOk = m.band65_150RmsDb == null || m.band65_150RmsDb < -42;
const clipOk = (m.clipCount ?? 0) === 0;
const peakOk = m.peakDb == null || m.peakDb < -1;
const pass = humOk && clipOk && peakOk;
console.log(JSON.stringify({ file: path.resolve(target), ...m, humOk, clipOk, peakOk, pass }, null, 2));
process.exit(pass ? 0 : 1);