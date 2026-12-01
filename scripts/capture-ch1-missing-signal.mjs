#!/usr/bin/env node
/**
 * Record Missing Signal Chapter 1 as 8 scene MP4s (~12–20 min) + master.
 * Uses sequential Playwright contexts with persisted solo save state (reliable 1080p video).
 */
import fs from "node:fs";
import path from "node:path";
import { spawnSync } from "node:child_process";
import { chromium } from "playwright";
import {
  AUDIO_INIT, writeCapture, muxVideoAudio, analyzeAudioMetrics
} from "./capture-page-audio.mjs";

const base = process.env.PUNK_BASE || "http://127.0.0.1:3466";
const outDir = process.env.CH1_CAPTURE_OUT || "/opt/cursor/artifacts/punk-me-ch1-capture";
const viewport = { width: 1920, height: 1080 };
const SEG_MS = Number(process.env.CH1_SEG_MS || 95000);
fs.mkdirSync(outDir, { recursive: true });

const scenes = [
  { file: "01_world_intro.mp4", beat: "World intro — Pumpkingrad street atmosphere" },
  { file: "02_house13.mp4", beat: "House #13 exterior and interior" },
  { file: "03_characters.mp4", beat: "CYBER PUNK BLUE + Angelina + key characters" },
  { file: "04_exploration.mp4", beat: "District, shops, city/crypt build area" },
  { file: "05_first_quest.mp4", beat: "First quest progression" },
  { file: "06_cemetery_night.mp4", beat: "Cemetery night shift" },
  { file: "07_conflict_duel.mp4", beat: "Chain/magic duel" },
  { file: "08_cliffhanger.mp4", beat: "Cliffhanger — Chapter 2 card" }
];

const statePath = path.join(outDir, "capture-state.json");

async function dismissHowTo(page) {
  const howto = page.locator("#howToOverlay.active .howto-close, #howToOverlay.active button");
  if (await howto.count()) await howto.first().click({ force: true }).catch(() => {});
}

async function wander3d(page, ms) {
  const keys = ["KeyW", "KeyA", "KeyS", "KeyD"];
  const end = Date.now() + ms;
  let i = 0;
  while (Date.now() < end) {
    await page.evaluate(() => window.AudioManager?.unlockAudio?.());
    const k = keys[i % keys.length];
    await page.keyboard.down(k);
    await page.locator("#stage3d").click({ position: { x: 960, y: 540 }, force: true }).catch(() => {});
    await page.waitForTimeout(550);
    await page.keyboard.up(k);
    i += 1;
  }
}

async function tryPortal(page, loc) {
  await page.evaluate((to) => {
    if (window.goLocation && (!window.MissingSignal?.allowPortal || window.MissingSignal.allowPortal(to))) {
      window.goLocation(to);
    }
  }, loc).catch(() => {});
  await page.waitForTimeout(900);
}

async function advanceStory(page) {
  return page.evaluate(() => {
    const next = document.querySelector("#storyDialog.active #msNext");
    if (next) { next.click(); return "next"; }
    const st = window.MissingSignal?.debugState?.() || {};
    if (st.step === "s4_symbols") {
      const order = ["Знак дома", "Знак цепи", "Знак искры"];
      const label = order[st.symbols] || order[0];
      const btn = [...document.querySelectorAll("#angelinaGuide button")].find(b => b.textContent.includes(label));
      btn?.click();
      return btn ? "symbol" : "";
    }
    const choices = [...document.querySelectorAll("#angelinaGuide button.secondary")];
    if (choices.length) {
      const prefer = choices.find(b => /Договор|площад|башн|играть|блок/.test(b.textContent)) || choices[0];
      prefer.click();
      return "choice";
    }
    const act = document.getElementById("msAct");
    if (act) { act.click(); return "act"; }
    return "";
  });
}

async function dumpState(page) {
  return page.evaluate(() => ({
    storage: Object.fromEntries(Object.keys(localStorage).map(k => [k, localStorage.getItem(k)])),
    me: window.me
  }));
}

function stateInitScript(state) {
  if (!state) {
    return `localStorage.setItem("punkme_lang","ru"); localStorage.setItem("punkme_voice_mute","0");`;
  }
  return `(() => {
    const s = ${JSON.stringify(state.storage)};
    for (const k of Object.keys(s)) localStorage.setItem(k, s[k]);
    window.__punkRestoreMe = ${JSON.stringify(state.me)};
  })();`;
}

async function boot(page, state) {
  await page.goto(`${base}/?solo=1&v=ms-cap`, { waitUntil: "domcontentloaded", timeout: 90000 });
  if (!state) {
    await page.waitForFunction(() => /АНГЕЛИНА ПРОПАЛА|MISSING/.test(document.body.innerText), { timeout: 45000 }).catch(() => {});
    await page.waitForFunction(() => document.body.classList.contains("ms-cold-done"), { timeout: 45000 }).catch(() => {});
    await page.waitForFunction(() => document.querySelector("#charSelectConfirm"), { timeout: 60000 });
    await page.click('.char-pick[data-id="cobalt"]');
    await page.click("#charSelectConfirm");
  }
  await page.waitForFunction(() => window.__playerLoaded === true, { timeout: 90000 });
  if (state?.me) {
    await page.evaluate(me => {
      window.me = { ...window.me, ...me };
      window.__playerLoaded = true;
      window.saveMe?.();
    }, state.me);
  }
  await page.evaluate(() => window.AudioManager?.unlockAudio?.());
  await dismissHowTo(page);
}

async function recordSegment(browser, idx, state, runner) {
  const scene = scenes[idx];
  const context = await browser.newContext({
    viewport,
    recordVideo: { dir: outDir, size: viewport },
    deviceScaleFactor: 1
  });
  const page = await context.newPage();
  await page.addInitScript({ content: AUDIO_INIT });
  await page.addInitScript({ content: stateInitScript(state) });
  await page.addInitScript(() => {
    if (window.__punkRestoreMe) {
      const done = () => { window.me = { ...window.me, ...window.__punkRestoreMe }; };
      document.addEventListener("DOMContentLoaded", done, { once: true });
    }
  });
  await boot(page, state);
  const segEnd = Date.now() + SEG_MS;
  await runner(page, () => segEnd);
  const captured = await page.evaluate(() => window.__punkAudioStop?.() || null);
  const audioWebm = path.join(outDir, scene.file.replace(".mp4", ".webm"));
  writeCapture(captured, audioWebm);
  const newState = await dumpState(page).catch(() => state);
  const videoHandle = page.video();
  await context.close();
  const videoWebm = videoHandle ? await videoHandle.path() : null;
  const mp4 = path.join(outDir, scene.file);
  if (videoWebm && fs.existsSync(videoWebm)) {
    const silent = path.join(outDir, scene.file.replace(".mp4", ".silent.mp4"));
    spawnSync("ffmpeg", [
      "-y", "-i", videoWebm, "-c:v", "libx264", "-preset", "fast", "-crf", "20",
      "-pix_fmt", "yuv420p", "-r", "30", silent
    ], { stdio: "ignore" });
    if (fs.existsSync(audioWebm) && muxVideoAudio(silent, audioWebm, mp4)) {
      fs.unlinkSync(silent);
    } else if (fs.existsSync(silent)) {
      fs.renameSync(silent, mp4);
    }
  }
  const metrics = fs.existsSync(mp4) ? analyzeAudioMetrics(mp4) : null;
  const png = path.join(outDir, scene.file.replace(".mp4", ".png"));
  if (fs.existsSync(mp4)) {
    spawnSync("ffmpeg", ["-y", "-ss", "1.5", "-i", mp4, "-frames:v", "1", "-q:v", "2", png], { stdio: "ignore" });
  }
  return { scene, mp4, metrics, newState };
}

function concatMaster(clips, dest) {
  const list = path.join(outDir, "concat-list.txt");
  fs.writeFileSync(list, clips.map(c => `file '${c.replace(/'/g, "'\\''")}'`).join("\n"));
  spawnSync("ffmpeg", [
    "-y", "-f", "concat", "-safe", "0", "-i", list,
    "-c:v", "libx264", "-preset", "fast", "-crf", "20", "-pix_fmt", "yuv420p", "-r", "30",
    "-c:a", "aac", "-b:a", "192k", "-ar", "48000", "-ac", "2",
    dest
  ], { stdio: "ignore" });
}

const browser = await chromium.launch({
  headless: true,
  args: ["--use-gl=angle", "--use-angle=swiftshader", "--autoplay-policy=no-user-gesture-required"]
});

let state = null;
const clipPaths = [];
const manifestClips = [];

const runners = [
  async (page) => { await wander3d(page, SEG_MS - 5000); },
  async (page) => { await wander3d(page, SEG_MS - 8000); await page.keyboard.press("e"); },
  async (page) => { await page.keyboard.press("e"); await wander3d(page, SEG_MS - 12000); },
  async (page) => {
    await tryPortal(page, "street");
    await wander3d(page, Math.floor(SEG_MS / 2));
    await tryPortal(page, "city");
    await wander3d(page, Math.floor(SEG_MS / 2));
  },
  async (page, until) => {
    while (Date.now() < until()) {
      await advanceStory(page);
      await page.waitForTimeout(120);
      const ending = await page.evaluate(() => document.querySelector(".chapter-ending.active .chapter-ending-title")?.textContent || "");
      if (/ГЛАВА 2/.test(ending)) break;
      if (!(await advanceStory(page))) await wander3d(page, 2000);
    }
  },
  async (page) => {
    await tryPortal(page, "cemetery");
    await wander3d(page, SEG_MS - 8000);
  },
  async (page, until) => {
    while (Date.now() < until()) {
      const snap = await page.evaluate(() => ({
        tell: document.querySelector("#duel3dHud.duel-tell") != null,
        hud: document.querySelector("#duel3dHud:not(.hidden)") != null
      }));
      if (snap.tell) await page.evaluate(() => window.duel3dBlock?.());
      else if (snap.hud) await page.evaluate(() => window.duel3dAttack?.());
      else await advanceStory(page);
      await page.waitForTimeout(150);
    }
  },
  async (page, until) => {
    while (Date.now() < until()) {
      const ending = await page.evaluate(() => document.querySelector(".chapter-ending.active .chapter-ending-title")?.textContent || "");
      if (/ГЛАВА 2/.test(ending)) break;
      await advanceStory(page);
      await page.waitForTimeout(200);
    }
    await page.waitForTimeout(3000);
  }
];

for (let i = 0; i < scenes.length; i++) {
  console.log("segment", i + 1, scenes[i].file);
  const seg = await recordSegment(browser, i, state, runners[i]);
  state = seg.newState;
  fs.writeFileSync(statePath, JSON.stringify(state, null, 2));
  if (fs.existsSync(seg.mp4)) clipPaths.push(seg.mp4);
  manifestClips.push({
    file: scenes[i].file,
    beat: scenes[i].beat,
    durationSec: seg.metrics?.durationSec ?? null,
    resolution: "1920x1080",
    fps: 30,
    audio: seg.metrics
  });
}

await browser.close();

const masterMp4 = path.join(outDir, "ch1_master_1080p.mp4");
if (clipPaths.length) concatMaster(clipPaths, masterMp4);
const masterMetrics = fs.existsSync(masterMp4) ? analyzeAudioMetrics(masterMp4) : null;
const manifest = {
  capturedAt: new Date().toISOString(),
  playId: "ms-signal",
  hero: "cobalt (CYBER PUNK BLUE)",
  companion: "Angelina",
  segMs: SEG_MS,
  master: {
    file: "ch1_master_1080p.mp4",
    durationSec: masterMetrics?.durationSec ?? null,
    resolution: "1920x1080",
    fps: 30,
    audio: masterMetrics
  },
  clips: manifestClips
};
fs.writeFileSync(path.join(outDir, "manifest.json"), JSON.stringify(manifest, null, 2));
console.log(JSON.stringify({
  clips: clipPaths.length,
  totalSec: manifestClips.reduce((s, c) => s + (c.durationSec || 0), 0),
  masterMetrics
}, null, 2));