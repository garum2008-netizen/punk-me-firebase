#!/usr/bin/env node
import fs from "node:fs";
import path from "node:path";
import { spawnSync } from "node:child_process";
import { chromium } from "playwright";
import { AUDIO_INIT, CAPTURE_BOOT_INIT, writeCapture, muxVideoAudio, analyzeAudioMetrics } from "./capture-page-audio.mjs";

const base = process.env.PUNK_BASE || "http://127.0.0.1:3466";
const outDir = process.env.C2_DEMO_OUT || "/opt/cursor/artifacts/angelina-c2-web-demo";
const viewport = { width: 1920, height: 1080 };
fs.mkdirSync(outDir, { recursive: true });

async function dismissHowTo(page) {
  await page.locator("#howToOverlay.active .howto-close, #howToOverlay.active button.btn").first()
    .click({ force: true, timeout: 3000 }).catch(() => {});
  await page.evaluate(() => document.getElementById("howToOverlay")?.classList.remove("active"));
}

async function playThrough(page) {
  await page.goto(`${base}/?solo=1`, { waitUntil: "networkidle" });
  await page.waitForTimeout(900);
  await dismissHowTo(page);
  const confirm = page.locator("#charSelectConfirm");
  await confirm.waitFor({ state: "visible", timeout: 25000 });
  await confirm.click();
  await page.waitForSelector("#angelinaC2Host:not([hidden])", { timeout: 20000 }).catch(() => {});
  await page.waitForTimeout(5000);
  await page.screenshot({ path: path.join(outDir, "keyframe_01_play_greeting.png") });
  await page.evaluate(() => window.goLocation?.("street", true));
  await page.waitForTimeout(4000);
  await page.screenshot({ path: path.join(outDir, "keyframe_02_street_reaction.png") });
  await page.evaluate(() => typeof setLanguage === "function" && setLanguage("en", true));
  await page.waitForTimeout(4500);
  await page.screenshot({ path: path.join(outDir, "keyframe_03_en_switch.png") });
  await page.locator("#angelinaC2Skip").click({ force: true }).catch(() => {});
  await page.waitForTimeout(1500);
  await page.screenshot({ path: path.join(outDir, "keyframe_04_skip.png") });
  await page.waitForTimeout(500);
}

const browser = await chromium.launch({
  headless: true,
  args: ["--use-gl=angle", "--use-angle=swiftshader", "--autoplay-policy=no-user-gesture-required"]
});
const context = await browser.newContext({
  viewport,
  recordVideo: { dir: outDir, size: viewport }
});
await context.addInitScript(AUDIO_INIT);
await context.addInitScript(CAPTURE_BOOT_INIT);
const page = await context.newPage();
await playThrough(page);
const captured = await page.evaluate(() => window.__punkAudioStop?.() || null);
const audioWebm = path.join(outDir, "angelina_c2_demo_audio.webm");
writeCapture(captured, audioWebm);
const videoHandle = page.video();
await context.close();
await browser.close();

const videoWebm = videoHandle ? await videoHandle.path() : null;
const silent = path.join(outDir, "angelina_c2_demo_silent.mp4");
const finalMp4 = path.join(outDir, "angelina_c2_demo_1080p.mp4");
if (videoWebm && fs.existsSync(videoWebm)) {
  spawnSync("ffmpeg", [
    "-y", "-i", videoWebm, "-c:v", "libx264", "-preset", "fast", "-crf", "20",
    "-pix_fmt", "yuv420p", "-r", "30", silent
  ], { stdio: "ignore" });
  if (fs.existsSync(audioWebm) && muxVideoAudio(silent, audioWebm, finalMp4)) {
    try { fs.unlinkSync(silent); } catch (_) {}
  } else if (fs.existsSync(silent)) {
    fs.renameSync(silent, finalMp4);
  }
  try { fs.unlinkSync(videoWebm); } catch (_) {}
}
const metricsFile = path.join(outDir, "audio_metrics.json");
if (fs.existsSync(finalMp4)) {
  fs.writeFileSync(metricsFile, JSON.stringify(analyzeAudioMetrics(finalMp4), null, 2));
}
fs.writeFileSync(path.join(outDir, "manifest.json"), JSON.stringify({
  capturedAt: new Date().toISOString(),
  resolution: "1920x1080",
  fps: 30,
  video: "angelina_c2_demo_1080p.mp4",
  keyframes: [
    "keyframe_01_play_greeting.png",
    "keyframe_02_street_reaction.png",
    "keyframe_03_en_switch.png",
    "keyframe_04_skip.png"
  ],
  voicePreset: "svetlana-ava (ru-RU-SvetlanaNeural +8% +12Hz, en-US-AvaNeural +8% +14Hz)"
}, null, 2));
console.log("done", outDir);