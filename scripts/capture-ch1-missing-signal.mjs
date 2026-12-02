#!/usr/bin/env node
/**
 * Record Missing Signal Chapter 1 — 8 scene MP4s + master + contact sheet.
 */
import fs from "node:fs";
import path from "node:path";
import { spawnSync } from "node:child_process";
import { chromium } from "playwright";
import {
  AUDIO_INIT, CAPTURE_BOOT_INIT, writeCapture, muxVideoAudio, analyzeAudioMetrics
} from "./capture-page-audio.mjs";

const base = process.env.PUNK_BASE || "http://127.0.0.1:3466";
const outDir = process.env.CH1_CAPTURE_OUT || "/opt/cursor/artifacts/punk-me-ch1-capture";
const viewport = { width: 1920, height: 1080 };
const SEG_MS = Number(process.env.CH1_SEG_MS || 90000);
const KEYFRAME_SEC = 45;
fs.mkdirSync(outDir, { recursive: true });

const scenes = [
  { file: "01_world_intro.mp4", beat: "3D street / Pumpkingrad establishing (post cold-open)", cold: true, loc: "street", step: "s1_phone" },
  { file: "02_house13.mp4", beat: "House #13 interior", loc: "room", step: "s1_door", flags: { missing_card_seen: true, signal_heard: true, phone_watched: true } },
  { file: "03_characters.mp4", beat: "CYBER PUNK BLUE + Angelina + NPCs", loc: "street", step: "s3_choice", flags: { door_unlocked: true, chains_version: true, sparks_version: true, razor_path: "negotiate" } },
  { file: "04_exploration.mp4", beat: "District / shops / city build", loc: "city", step: "s4_enter", flags: { door_unlocked: true, cctv_seen: true, symbols: 2, companion: false } },
  { file: "05_first_quest.mp4", beat: "First quest progression", loc: "street", step: "s5_fork", flags: { companion: true, cctv_seen: true, symbols: 3 } },
  { file: "06_cemetery_night.mp4", beat: "Cemetery night — REST IN PUNK", loc: "cemetery", step: "s6_radio", flags: { companion: true, radio_found: false, generator_on: false } },
  { file: "07_conflict_duel.mp4", beat: "3D chain / magic duel", loc: "street", step: "s6_duel", flags: { companion: true, generator_on: true, twist_seen: false } },
  { file: "08_cliffhanger.mp4", beat: "Chapter 2 cliffhanger card", loc: "room", step: "end", flags: { chapter_ended: true, twist_seen: true } }
];

async function dismissUi(page) {
  await page.evaluate(() => {
    document.getElementById("howToOverlay")?.classList.remove("active");
    document.getElementById("chapterCrawl")?.classList.remove("active", "ms-card");
    document.getElementById("chapterCrawl")?.setAttribute("aria-hidden", "true");
    document.getElementById("storyDialog")?.classList.remove("active");
    document.querySelector(".chapter-ending")?.classList.remove("active");
    document.body.classList.add("ms-cold-done");
    document.body.classList.remove("ms-cold-open");
    const qb = document.querySelector(".hud-quests-wrap");
    if (qb) qb.classList.add("collapsed");
  });
  const btn = page.locator("#howToOverlay.active .howto-close, #howToOverlay.active button.btn");
  if (await btn.count()) await btn.first().click({ force: true }).catch(() => {});
}

async function ensureAudio(page) {
  await page.evaluate(async () => {
    await window.AudioManager?.unlockAudio?.();
    const loc = window.me?.location || "street";
    window.AudioManager?.setLocationMusic?.(loc);
    for (let i = 0; i < 4; i++) {
      window.AudioManager?.playSfx?.("ui_click");
      window.AudioManager?.playSfx?.("footstep");
      await new Promise(r => setTimeout(r, 120));
    }
  });
  await page.waitForTimeout(600);
}

async function applySceneState(page, scene, first) {
  await page.evaluate(({ scene: sc, first: isFirst }) => {
    window.__skipMissingCold = !isFirst;
    window.__msColdDone = true;
    const flags = {
      missing_card_seen: true,
      signal_heard: true,
      phone_watched: true,
      door_unlocked: true,
      cctv_seen: true,
      ...(sc.flags || {})
    };
    window.me = window.me || {};
    window.me.onboarding = { step: 8, progress: {}, done: true, paid: {
      move: true, go_street: true, talk_razor: true, visit_cemetery: true,
      win_fight: true, shop_buy: true, room_decor: true, city_build: true
    }};
    window.me.chapter1 = { playId: "ms-signal", crawlSeen: true, finaleSeen: false, ended: sc.step === "end" };
    window.me.missingSignal = { step: sc.step, flags, symbols: sc.flags?.symbols || 0 };
    window.me.characterId = "cobalt";
    const targetLoc = sc.loc || window.me.location;
    if (targetLoc) window.me.location = targetLoc;
    window.World3D?.setLocation?.(targetLoc);
    window.goLocation?.(targetLoc, true);
    document.body.classList.remove("ms-blackout", "ms-cold-open");
    document.body.classList.add("ms-cold-done", "clean-capture");
    const ag = document.getElementById("angelinaGuide");
    if (ag) ag.hidden = true;
    document.getElementById("howToOverlay")?.classList.remove("active");
    if (sc.step === "s6_duel" || sc.step === "end") {
      window.MissingSignal?.boot?.();
    } else {
      window.MissingSignal?.refresh?.();
    }
    window.syncStage3D?.();
    window.World3D?.resize?.();
    window.AudioManager?.unlockAudio?.();
    window.AudioManager?.setLocationMusic?.(sc.loc || window.me.location);
  }, { scene, first });
  await page.waitForTimeout(2200);
}

async function wander3d(page, ms) {
  const keys = ["KeyW", "KeyA", "KeyS", "KeyD"];
  const end = Date.now() + ms;
  let i = 0;
  while (Date.now() < end) {
    if (i % 4 === 0) {
      await page.evaluate(async () => {
        await window.AudioManager?.unlockAudio?.();
        window.AudioManager?.setLocationMusic?.(window.me?.location || "street");
        window.AudioManager?.playSfx?.("footstep");
        window.AudioManager?.playSfx?.("ui_click");
      });
    }
    const k = keys[i % keys.length];
    await page.keyboard.down(k);
    await page.locator("#stage3d").click({ position: { x: 960, y: 540 }, force: true }).catch(() => {});
    await page.waitForTimeout(520);
    await page.keyboard.up(k);
    i += 1;
  }
}

async function advanceStory(page, until) {
  while (Date.now() < until) {
    const snap = await page.evaluate(() => ({
      tell: document.querySelector("#duel3dHud.duel-tell") != null,
      hud: document.querySelector("#duel3dHud:not(.hidden)") != null,
      ending: document.querySelector(".chapter-ending.active .chapter-ending-title")?.textContent || ""
    }));
    if (/ГЛАВА 2/.test(snap.ending) && until > Date.now() - 5000) break;
    if (snap.tell) await page.evaluate(() => window.duel3dBlock?.());
    else if (snap.hud) await page.evaluate(() => window.duel3dAttack?.());
    else {
      await page.evaluate(() => {
        const next = document.querySelector("#storyDialog.active #msNext");
        if (next) { next.click(); return; }
        const act = document.getElementById("msAct");
        act?.click();
        const choices = [...document.querySelectorAll("#angelinaGuide button.secondary")];
        choices[0]?.click();
      });
    }
    await page.waitForTimeout(140);
  }
}

async function runColdIntro(page) {
  await page.waitForFunction(() => /АНГЕЛИНА ПРОПАЛА|MISSING/.test(document.body.innerText), { timeout: 45000 });
  await page.waitForFunction(() => document.body.classList.contains("ms-cold-done"), { timeout: 45000 });
  await page.click('.char-pick[data-id="cobalt"]');
  await page.click("#charSelectConfirm");
  await page.waitForFunction(() => window.__playerLoaded === true, { timeout: 90000 });
  await dismissUi(page);
  await applySceneState(page, scenes[0], true);
  await ensureAudio(page);
  await wander3d(page, SEG_MS - 12000);
}

async function bootFresh(page) {
  await page.goto(`${base}/?solo=1&cleanCapture=1&v=ms-cap2`, { waitUntil: "domcontentloaded", timeout: 90000 });
  await page.waitForFunction(() => document.querySelector("#charSelectConfirm") || window.__playerLoaded, { timeout: 90000 });
  if (await page.locator("#charSelectConfirm").count()) {
    await page.click('.char-pick[data-id="cobalt"]');
    await page.click("#charSelectConfirm");
  }
  await page.waitForFunction(() => window.__playerLoaded === true, { timeout: 90000 });
  await dismissUi(page);
  await ensureAudio(page);
}

async function recordSegment(browser, scene, idx) {
  const context = await browser.newContext({
    viewport,
    recordVideo: { dir: outDir, size: viewport },
    deviceScaleFactor: 1
  });
  const page = await context.newPage();
  await page.addInitScript({ content: CAPTURE_BOOT_INIT });
  await page.addInitScript({ content: AUDIO_INIT });

  if (idx === 0) {
    await page.goto(`${base}/?solo=1&cleanCapture=1&v=ms-cap2`, { waitUntil: "domcontentloaded", timeout: 90000 });
    await runColdIntro(page);
  } else {
    await bootFresh(page);
    await applySceneState(page, scene, false);
    await dismissUi(page);
    if (scene.step === "s6_duel" || scene.step === "end") {
      await advanceStory(page, Date.now() + SEG_MS);
    } else {
      await wander3d(page, SEG_MS - 8000);
      if (scene.step === "end") {
        await page.waitForTimeout(5000);
      }
    }
  }

  const captured = await page.evaluate(() => window.__punkAudioStop?.() || null);
  const audioWebm = path.join(outDir, scene.file.replace(".mp4", ".webm"));
  writeCapture(captured, audioWebm);
  const videoHandle = page.video();
  await context.close();
  const videoWebm = videoHandle ? await videoHandle.path() : null;
  const mp4 = path.join(outDir, scene.file);
  const silent = path.join(outDir, scene.file.replace(".mp4", ".silent.mp4"));
  if (videoWebm && fs.existsSync(videoWebm)) {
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
  return { mp4, metrics };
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

function buildContactSheet(clipPaths, dest) {
  const frames = clipPaths.map((c, i) => {
    const f = path.join(outDir, `_kf45_${i}.png`);
    spawnSync("ffmpeg", ["-y", "-ss", String(KEYFRAME_SEC), "-i", c, "-frames:v", "1", "-q:v", "2", f], { stdio: "ignore" });
    return f;
  }).filter(f => fs.existsSync(f));
  if (frames.length !== 8) return false;
  const inputs = frames.flatMap(f => ["-i", f]);
  spawnSync("ffmpeg", [
    "-y", ...inputs,
    "-filter_complex",
    "[0:v]scale=480:270[k0];[1:v]scale=480:270[k1];[2:v]scale=480:270[k2];[3:v]scale=480:270[k3];" +
    "[4:v]scale=480:270[k4];[5:v]scale=480:270[k5];[6:v]scale=480:270[k6];[7:v]scale=480:270[k7];" +
    "[k0][k1][k2][k3]hstack=inputs=4[top];[k4][k5][k6][k7]hstack=inputs=4[bot];[top][bot]vstack=inputs=2[v]",
    "-map", "[v]", dest
  ], { stdio: "ignore" });
  frames.forEach(f => { try { fs.unlinkSync(f); } catch (_) {} });
  return fs.existsSync(dest);
}

function pruneArtifacts(keep) {
  for (const name of fs.readdirSync(outDir)) {
    if (!keep.has(name)) {
      try { fs.unlinkSync(path.join(outDir, name)); } catch (_) {}
    }
  }
}

const browser = await chromium.launch({
  headless: true,
  args: ["--use-gl=angle", "--use-angle=swiftshader", "--autoplay-policy=no-user-gesture-required"]
});

const clipPaths = [];
const manifestClips = [];

for (let i = 0; i < scenes.length; i++) {
  console.log("segment", i + 1, scenes[i].file, scenes[i].loc);
  const { mp4, metrics } = await recordSegment(browser, scenes[i], i);
  if (fs.existsSync(mp4)) clipPaths.push(mp4);
  manifestClips.push({
    file: scenes[i].file,
    beat: scenes[i].beat,
    location: scenes[i].loc,
    durationSec: metrics?.durationSec ?? null,
    resolution: "1920x1080",
    fps: 30,
    audio: metrics
  });
}
await browser.close();

const masterMp4 = path.join(outDir, "ch1_master_1080p.mp4");
concatMaster(clipPaths, masterMp4);
const masterMetrics = analyzeAudioMetrics(masterMp4);
const contactSheet = path.join(outDir, "keyframes_contact_sheet.png");
buildContactSheet(clipPaths, contactSheet);

const manifest = {
  capturedAt: new Date().toISOString(),
  playId: "ms-signal",
  hero: "cobalt (CYBER PUNK BLUE)",
  companion: "Angelina",
  cleanCapture: true,
  master: {
    file: "ch1_master_1080p.mp4",
    resolution: "1920x1080",
    fps: 30,
    ...masterMetrics
  },
  clips: manifestClips
};
fs.writeFileSync(path.join(outDir, "manifest.json"), JSON.stringify(manifest, null, 2));

const keep = new Set([
  "ch1_master_1080p.mp4", "manifest.json", "keyframes_contact_sheet.png",
  ...scenes.map(s => s.file)
]);
pruneArtifacts(keep);

console.log(JSON.stringify({
  totalSec: manifestClips.reduce((s, c) => s + (c.audio?.durationSec || 0), 0),
  masterMetrics,
  contactSheet: fs.existsSync(contactSheet)
}, null, 2));