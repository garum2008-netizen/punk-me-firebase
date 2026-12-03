#!/usr/bin/env node
import fs from "node:fs";
import path from "node:path";
import { spawnSync } from "node:child_process";
import { chromium } from "playwright";
import { AUDIO_INIT, writeCapture, muxVideoAudio, analyzeAudioMetrics } from "./capture-page-audio.mjs";

const C2_DEMO_BOOT_INIT = `(() => {
  localStorage.setItem("punkme_lang", "ru");
  localStorage.setItem("punkme_voice_mute", "0");
  localStorage.setItem("punkme_howto_seen", "1");
  localStorage.setItem("punkme_audio_v1", JSON.stringify({
    music: 0.85, speech: 0.9, sfx: 0.82, muted: false, temporaryVoice: false
  }));
})();`;

const base = process.env.PUNK_BASE || "http://127.0.0.1:3466";
const outDir = process.env.C2_DEMO_OUT || "/opt/cursor/artifacts/angelina-c2-web-demo";
const viewport = { width: 1920, height: 1080 };
fs.mkdirSync(outDir, { recursive: true });

async function dismissHowTo(page) {
  await page.evaluate(() => {
    try { localStorage.setItem("punkme_howto_seen", "1"); } catch (e) {}
    document.getElementById("howToOverlay")?.classList.remove("active");
    window.__punkDeferHowToUntil = Date.now() + 600000;
  });
  await page.locator("#howToOverlay.active .howto-close, #howToOverlay.active button.btn").first()
    .click({ force: true, timeout: 1500 }).catch(() => {});
}

async function ensureNoHowTo(page) {
  await dismissHowTo(page);
}

async function playThrough(page) {
  page.setDefaultTimeout(120000);
  await page.goto(`${base}/?solo=1&v=c2demo`, { waitUntil: "domcontentloaded" });
  await page.waitForSelector("#charSelectConfirm", { timeout: 60000 });
  await ensureNoHowTo(page);
  await page.evaluate(() => {
    if (typeof setLanguage === "function") setLanguage("ru", true);
  });
  await page.waitForTimeout(600);
  const confirm = page.locator("#charSelectConfirm");
  await confirm.waitFor({ state: "visible", timeout: 25000 });
  await confirm.click({ force: true });
  await page.waitForTimeout(600);
  await page.evaluate(() => {
    if (!window.__playerLoaded) {
      window.pickCharacterAndContinue?.({
        id: "cobalt",
        look: { hair: "pink", jacket: "leather", accessory: "chains", skin: "porcelain", hairStyle: "braids" }
      });
    }
  });
  await page.waitForFunction(
    () => window.__playerLoaded && typeof window.AngelinaC2Guide?.speakLine === "function",
    { timeout: 90000 }
  );
  await page.waitForTimeout(1500);
  await page.evaluate(async () => {
    const sub = document.getElementById("angelinaC2Sub")?.textContent || "";
    if (!/доме|Пампкинград|тринадцать|Ангелина/i.test(sub)) {
      window.AngelinaC2Guide?.resetSession?.();
      await window.AngelinaC2Guide?.speakLine?.("c2_welcome_play", { force: true });
    }
  });
  for (let i = 0; i < 6; i++) {
    await page.waitForTimeout(350);
    await dismissHowTo(page);
  }
  await ensureNoHowTo(page);
  await page.waitForSelector("#angelinaC2Host", { timeout: 60000 });
  await page.waitForFunction(
    () => !document.getElementById("charSelect")?.classList.contains("active"),
    { timeout: 90000 }
  );
  await page.waitForFunction(
    () => {
      const host = document.getElementById("angelinaC2Host");
      const sub = document.getElementById("angelinaC2Sub")?.textContent || "";
      return host && !host.hidden && /доме|Пампкинград|тринадцать|Ангелина/i.test(sub);
    },
    { timeout: 90000 }
  );
  await page.waitForTimeout(2000);
  await ensureNoHowTo(page);
  await page.screenshot({ path: path.join(outDir, "keyframe_01_play_greeting.png") });

  await dismissHowTo(page);
  await page.evaluate(() => {
    try {
      if (window.MissingSignal?.owns?.(window.me)) {
        const st = window.StoryEngine?.ensureStoryState?.(window.me);
        if (st?.flags) {
          st.flags.door_unlocked = true;
          st.flags.cctv_seen = true;
        }
      }
    } catch (e) {}
    window.goLocation?.("street", true);
    if (window.me?.location !== "street") {
      window.me.location = "street";
      window.World3D?.setLocation?.("street");
      window.renderAll?.();
      window.syncStage3D?.();
      window.AngelinaC2Guide?.onLocation?.("street");
    }
  });
  await page.waitForFunction(() => window.me?.location === "street", { timeout: 30000 });
  await page.evaluate(async () => {
    if (!/Рейзор|улиц/i.test(document.getElementById("angelinaC2Sub")?.textContent || "")) {
      await window.AngelinaC2Guide?.speakLine?.("c2_street_razor", { force: true });
    }
  });
  await page.waitForFunction(
    () => /Рейзор|улиц/i.test(document.getElementById("angelinaC2Sub")?.textContent || ""),
    { timeout: 30000 }
  );
  await page.waitForTimeout(1500);
  await ensureNoHowTo(page);
  await page.screenshot({ path: path.join(outDir, "keyframe_02_street_reaction.png") });

  await page.locator("#langSwitch button[data-lang='en']").click({ force: true });
  await page.evaluate(async () => {
    const id = window.AngelinaC2Guide?.currentLineId || "c2_street_razor";
    await window.AngelinaC2Guide?.speakLine?.(id, { force: true });
  });
  await page.waitForFunction(
    () => /Razor/i.test(document.getElementById("angelinaC2Sub")?.textContent || ""),
    { timeout: 60000 }
  );
  await page.waitForTimeout(1200);
  await ensureNoHowTo(page);
  await page.screenshot({ path: path.join(outDir, "keyframe_03_en_switch.png") });

  await page.locator("#angelinaC2Skip").click({ force: true });
  await page.waitForTimeout(1200);
  await page.screenshot({ path: path.join(outDir, "keyframe_04_skip.png") });
  await page.waitForTimeout(400);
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
await context.addInitScript(C2_DEMO_BOOT_INIT);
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
  startLang: "ru",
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