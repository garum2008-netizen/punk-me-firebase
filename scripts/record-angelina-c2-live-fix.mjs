#!/usr/bin/env node
/**
 * Live-fix verification: mouth closeup + kitchen/street/skip + 1080p clip.
 */
import fs from "node:fs";
import path from "node:path";
import { spawnSync } from "node:child_process";
import { chromium } from "playwright";
import { AUDIO_INIT, writeCapture, muxVideoAudio, analyzeAudioMetrics } from "./capture-page-audio.mjs";

const base = process.env.PUNK_BASE || "http://127.0.0.1:3466";
const outDir = process.env.C2_LIVE_FIX_OUT || "/opt/cursor/artifacts/angelina-c2-live-fix";
const viewport = { width: 1920, height: 1080 };
const C2_BOOT = `(() => {
  localStorage.setItem("punkme_lang", "en");
  localStorage.setItem("punkme_howto_seen", "1");
  localStorage.setItem("punkme_voice_mute", "0");
})();`;

fs.mkdirSync(outDir, { recursive: true });

async function bootRoom(page) {
  await page.goto(`${base}/?solo=1&v=c2live`, { waitUntil: "domcontentloaded" });
  await page.evaluate(() => {
    document.getElementById("howToOverlay")?.classList.remove("active");
    localStorage.setItem("punkme_howto_seen", "1");
  });
  await page.waitForSelector("#charSelectConfirm", { timeout: 60000 });
  await page.locator("#charSelectConfirm").click({ force: true });
  await page.waitForTimeout(400);
  await page.evaluate(() => {
    if (!window.__playerLoaded) {
      window.pickCharacterAndContinue?.({
        id: "cobalt",
        look: { hair: "pink", jacket: "leather", accessory: "chains", skin: "porcelain", hairStyle: "braids" }
      });
    }
  });
  await page.waitForFunction(() => window.__playerLoaded, { timeout: 90000 });
  await page.waitForFunction(() => {
    const h = document.getElementById("angelinaC2Host");
    return h && !h.hidden;
  }, { timeout: 90000 });
  await page.evaluate(() => {
    document.body.classList.add("ms-cold-done");
    document.body.classList.remove("ms-cold-open", "ms-blackout");
    window.__msColdDone = true;
    window.__skipMissingCold = true;
    document.getElementById("chapterCrawl")?.classList.remove("active", "ms-card");
    document.getElementById("storyDialog")?.classList.remove("active");
    if (window.me) {
      window.me.chapter1 = { ...(window.me.chapter1 || {}), crawlSeen: true };
      window.me.onboarding = { step: 8, progress: {}, done: true, paid: { move: true, go_street: true } };
    }
  });
  await page.waitForTimeout(800);
}

async function captureMouthCloseup(page) {
  await page.evaluate(async () => {
    await window.AngelinaC2Guide?.speakLine?.("c2_welcome_play", { force: true });
  });
  await page.waitForTimeout(3200);
  await page.screenshot({ path: path.join(outDir, "kf_01_speaking_mouth_closeup.png"), fullPage: false });
  await page.evaluate(() => {
    const c = document.getElementById("angelinaC2Canvas");
    const host = document.getElementById("angelinaC2Host");
    if (!c || !host) return;
    const z = document.createElement("canvas");
    z.width = 240;
    z.height = 200;
    const zc = z.getContext("2d");
    zc.drawImage(c, 90, 120, 300, 260, 0, 0, 240, 200);
    const a = document.createElement("a");
  });
  const mouthCrop = await page.evaluate(() => {
    const c = document.getElementById("angelinaC2Canvas");
    if (!c) return null;
    const z = document.createElement("canvas");
    z.width = 280;
    z.height = 220;
    const zc = z.getContext("2d");
    zc.drawImage(c, 85, 115, 310, 270, 0, 0, 280, 220);
    return z.toDataURL("image/png");
  });
  if (mouthCrop) {
    const b64 = mouthCrop.split(",")[1];
    fs.writeFileSync(path.join(outDir, "kf_01_mouth_zoom.png"), Buffer.from(b64, "base64"));
  }
}

async function goKitchen(page) {
  await page.evaluate(() => {
    window.goLocation?.("kitchen", true);
    if (window.me?.location !== "kitchen") {
      window.me.location = "kitchen";
      window.World3D?.setLocation?.("kitchen");
      window.renderAll?.();
      window.syncStage3D?.();
    }
    window.AngelinaC2Guide?.ensureVisible?.();
    location.hash = "#kitchen";
  });
  await page.waitForFunction(() => window.me?.location === "kitchen", { timeout: 30000 });
  await page.waitForFunction(() => {
    const h = document.getElementById("angelinaC2Host");
    return h && !h.hidden;
  }, { timeout: 15000 });
  await page.waitForTimeout(1200);
  await page.screenshot({ path: path.join(outDir, "kf_02_kitchen_scene.png") });
}

async function goStreet(page) {
  await page.evaluate(() => {
    try {
      if (window.MissingSignal?.owns?.(window.me)) {
        const st = window.StoryEngine?.ensureStoryState?.(window.me);
        if (st?.flags) st.flags.door_unlocked = true;
      }
    } catch (e) {}
    window.goLocation?.("street", true);
    if (window.me?.location !== "street") {
      window.me.location = "street";
      window.World3D?.setLocation?.("street");
      window.renderAll?.();
      window.syncStage3D?.();
    }
    window.AngelinaC2Guide?.ensureVisible?.();
  });
  await page.waitForFunction(() => window.me?.location === "street", { timeout: 60000 });
  await page.waitForFunction(() => {
    const h = document.getElementById("angelinaC2Host");
    return h && !h.hidden;
  }, { timeout: 15000 });
  await page.waitForTimeout(1000);
  await page.screenshot({ path: path.join(outDir, "kf_03_street_scene.png") });
}

async function doSkip(page) {
  await page.evaluate(async () => {
    await window.AngelinaC2Guide?.speakLine?.("c2_street_razor", { force: true });
  });
  await page.waitForTimeout(800);
  await page.locator("#angelinaC2Skip").click({ force: true });
  await page.waitForTimeout(1000);
  await page.screenshot({ path: path.join(outDir, "kf_04_after_skip.png") });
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
await context.addInitScript(C2_BOOT);
const page = await context.newPage();
page.setDefaultTimeout(120000);

await bootRoom(page);
await captureMouthCloseup(page);
await goKitchen(page);
await goStreet(page);
await doSkip(page);
await page.waitForTimeout(500);

const captured = await page.evaluate(() => window.__punkAudioStop?.() || null);
const audioWebm = path.join(outDir, "angelina_c2_fix_audio.webm");
writeCapture(captured, audioWebm);
const videoHandle = page.video();
await context.close();
await browser.close();

const videoWebm = videoHandle ? await videoHandle.path() : null;
const silent = path.join(outDir, "_silent.mp4");
const finalMp4 = path.join(outDir, "angelina_c2_fix_verify.mp4");
if (videoWebm && fs.existsSync(videoWebm)) {
  spawnSync("ffmpeg", ["-y", "-i", videoWebm, "-c:v", "libx264", "-preset", "fast", "-crf", "20", "-pix_fmt", "yuv420p", "-r", "30", silent], { stdio: "ignore" });
  if (fs.existsSync(audioWebm) && muxVideoAudio(silent, audioWebm, finalMp4)) {
    try { fs.unlinkSync(silent); } catch (_) {}
  } else if (fs.existsSync(silent)) fs.renameSync(silent, finalMp4);
  try { fs.unlinkSync(videoWebm); } catch (_) {}
}
if (fs.existsSync(finalMp4)) {
  fs.writeFileSync(path.join(outDir, "audio_metrics.json"), JSON.stringify(analyzeAudioMetrics(finalMp4), null, 2));
}
console.log("artifacts", outDir);