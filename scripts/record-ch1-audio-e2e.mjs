#!/usr/bin/env node
/**
 * Headed Chapter 1 capture with Web Audio bus muxed (run under xvfb-run on CI VMs).
 */
import fs from "node:fs";
import path from "node:path";
import { chromium } from "playwright";
import { AUDIO_INIT, CAPTURE_BOOT_INIT, writeCapture, muxVideoAudio, analyzeAudioMetrics } from "./capture-page-audio.mjs";

const base = process.env.PUNK_BASE || "http://127.0.0.1:3456";
const outDir = process.env.CH1_QA_OUT || "/opt/cursor/artifacts/punk-me-web-ch1-qa";
const viewport = { width: 1920, height: 1080 };
const headed = process.env.HEADED === "1" || process.env.HEADED === "true";
fs.mkdirSync(outDir, { recursive: true });

async function dismissHowTo(page) {
  const btn = page.locator("#howToOverlay.active .howto-close");
  if (await btn.isVisible().catch(() => false)) await btn.click({ force: true });
}

async function unlockAndSpeak(page) {
  await page.locator("#stage3d").click({ position: { x: 300, y: 280 }, force: true });
  await page.waitForTimeout(200);
  await page.evaluate(async () => {
    await window.AudioManager?.unlockAudio?.();
    window.AudioManager?.setLocationMusic?.(window.me?.location || "room");
  });
  await page.locator("#angelinaC2Replay").click({ timeout: 5000 }).catch(() => {});
  await page.evaluate(() => window.AngelinaC2Guide?.speakLine?.("c2_welcome_play", { replay: true }));
  await page.waitForTimeout(3200);
}

async function main() {
  const browser = await chromium.launch({
    headless: !headed,
    args: ["--use-gl=angle", "--use-angle=swiftshader", "--autoplay-policy=no-user-gesture-required"]
  });
  const context = await browser.newContext({
    viewport,
    recordVideo: { dir: outDir, size: viewport }
  });
  await context.addInitScript(CAPTURE_BOOT_INIT);
  await context.addInitScript(AUDIO_INIT);
  const page = await context.newPage();
  const errors = [];
  page.on("pageerror", e => {
    errors.push(e.message);
    if (errors.length <= 3) console.error("PAGEERROR stack:", e.stack || e.message);
  });

  await page.goto(`${base}/?solo=1&v=ch1-audio-e2e`, { waitUntil: "domcontentloaded", timeout: 120000 });
  await page.waitForSelector("#charSelectConfirm", { timeout: 90000 });
  await page.click('.char-pick[data-id="cobalt"]');
  await page.click("#charSelectConfirm");
  await page.waitForFunction(() => window.__playerLoaded, { timeout: 120000 });
  const crawlSkip = page.locator("#chapterCrawlSkip");
  if (await crawlSkip.isVisible().catch(() => false)) await crawlSkip.click();
  await dismissHowTo(page);

  await page.waitForFunction(() => {
    const h = document.getElementById("angelinaC2Host");
    return h && !h.hidden;
  }, { timeout: 60000 });
  await unlockAndSpeak(page);
  await page.waitForTimeout(2800);
  await page.screenshot({ path: path.join(outDir, "kf_01_room_angelina.png") });

  await page.evaluate(() => {
    window.goLocation?.("kitchen", true);
    window.AngelinaC2Guide?.ensureVisible?.();
  });
  await page.waitForFunction(() => window.me?.location === "kitchen", { timeout: 20000 });
  await page.waitForTimeout(800);
  await page.screenshot({ path: path.join(outDir, "kf_02_kitchen.png") });

  await page.evaluate(() => setLanguage("en", true));
  await page.waitForTimeout(500);
  await page.locator("#angelinaC2Skip").click();
  await page.evaluate(() => setLanguage("ru", true));
  await page.waitForTimeout(500);
  await page.screenshot({ path: path.join(outDir, "kf_ru_en_skip.png") });

  await page.locator('#navQuick button[onclick*="goLocation(\'street\')"]').click();
  await page.waitForFunction(() => window.me?.location === "street", { timeout: 25000 });
  await page.waitForTimeout(900);
  await page.screenshot({ path: path.join(outDir, "kf_street_nav.png") });

  await page.evaluate(() => {
    window.PlayV21?.endAllActivities?.();
    window.World3D?.startDuel3D?.("razor", { training: true, firstTo: 3 });
    window.World3D?.prepareDuelCapturePose?.("razor");
  });
  await page.waitForSelector("#duel3dHud:not(.hidden)", { timeout: 25000 });
  await page.screenshot({ path: path.join(outDir, "kf_03_duel_razor.png") });

  await page.evaluate(() => document.getElementById("accountModal")?.classList.add("active"));
  await page.screenshot({ path: path.join(outDir, "kf_05_auth_modal.png") });
  await page.evaluate(() => document.getElementById("accountModal")?.classList.remove("active"));

  await page.reload({ waitUntil: "domcontentloaded" });
  await page.waitForFunction(() => window.__playerLoaded, { timeout: 120000 });
  await dismissHowTo(page);
  await page.evaluate(() => {
    window.MissingSignal?.reconcileTrainingPortals?.();
    window.goLocation?.("street", true);
  });
  await page.waitForFunction(() => window.me?.location === "street", { timeout: 25000 });
  await unlockAndSpeak(page);
  await page.waitForTimeout(1200);
  await page.screenshot({ path: path.join(outDir, "kf_post_reload_street_nav.png") });
  await page.waitForTimeout(2500);

  const captured = await page.evaluate(() => window.__punkAudioStop?.());
  const video = page.video();
  await context.close();
  await browser.close();

  if (errors.length) {
    console.error("PAGEERRORS", errors);
    process.exit(1);
  }

  let webm = video ? await video.path() : "";
  const audioPath = path.join(outDir, "ch1_e2e_audio.webm");
  const mp4Path = path.join(outDir, "ch1_e2e_verify.mp4");
  const hasAudio = writeCapture(captured, audioPath);
  if (hasAudio && webm && fs.existsSync(webm)) {
    muxVideoAudio(webm, audioPath, mp4Path);
  } else if (webm && fs.existsSync(webm)) {
    fs.copyFileSync(webm, path.join(outDir, "ch1_e2e_verify_noaudio.webm"));
  }

  if (!fs.existsSync(mp4Path)) {
    console.error("FAIL no mp4 mux", { hasAudio, webm });
    process.exit(1);
  }
  const metrics = analyzeAudioMetrics(mp4Path);
  fs.writeFileSync(path.join(outDir, "audio_metrics.json"), JSON.stringify(metrics, null, 2));
  const humOk = metrics.band65_150RmsDb < -38 || metrics.band65_150RmsDb <= metrics.meanDb - 8;
  if (metrics.meanDb <= -60 || metrics.clipCount > 0 || !humOk) {
    console.error("FAIL audio metrics", metrics, { humOk });
    process.exit(1);
  }
  console.log("PASS audio e2e", metrics);
}

main().catch(e => {
  console.error(e);
  process.exit(1);
});