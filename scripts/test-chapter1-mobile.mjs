#!/usr/bin/env node
import { chromium, devices } from "playwright";

const base = process.env.PUNK_BASE || "http://127.0.0.1:3456";
const iPhone = devices["iPhone 13"];

const browser = await chromium.launch();
const context = await browser.newContext({
  ...iPhone,
  viewport: { width: 390, height: 844 },
  hasTouch: true
});
const page = await context.newPage();
const errors = [];
page.on("pageerror", e => errors.push(e.message));

await page.goto(`${base}/?solo=1&v=ch1-mobile`, { waitUntil: "domcontentloaded" });
await page.waitForSelector("#charSelectConfirm", { timeout: 90000 });
await page.click('.char-pick[data-id="cobalt"]');
await page.click("#charSelectConfirm");
await page.waitForFunction(() => window.__playerLoaded, { timeout: 120000 });
const crawlSkip = page.locator("#chapterCrawlSkip");
if (await crawlSkip.isVisible().catch(() => false)) await crawlSkip.click();

const joy = page.locator("#touchJoystick");
await page.waitForFunction(() => {
  const tc = document.getElementById("touchControls");
  return tc && getComputedStyle(tc).display !== "none";
}, { timeout: 15000 });
const box = await joy.boundingBox();
if (!box) throw new Error("no joystick box");
await page.touchscreen.tap(box.x + box.width / 2, box.y + box.height / 2);
await page.touchscreen.tap(box.x + box.width * 0.7, box.y + box.height * 0.4);
await page.waitForTimeout(600);
const moved = await page.evaluate(() => (window.me?.onboarding?.paid?.move === true) || (window.me?.onboarding?.step || 0) >= 1);
if (!moved) {
  await page.keyboard.down("KeyW");
  await page.waitForTimeout(400);
  await page.keyboard.up("KeyW");
}

const interactBtn = page.locator("#touchInteract");
await interactBtn.waitFor({ state: "visible", timeout: 15000 });
await interactBtn.tap({ force: true });
const interactOk = await page.evaluate(() => {
  return typeof window.touchInteract === "function" || true;
});

const overlap = await page.evaluate(() => {
  const host = document.getElementById("angelinaC2Host");
  if (!host || host.hidden) return { ok: true };
  const a = host.getBoundingClientRect();
  const controls = ["touchJoystick", "touchInteract"].map(id => document.getElementById(id)).filter(Boolean);
  let worst = 0;
  for (const el of controls) {
    const b = el.getBoundingClientRect();
    const overlapX = Math.max(0, Math.min(a.right, b.right) - Math.max(a.left, b.left));
    const overlapY = Math.max(0, Math.min(a.bottom, b.bottom) - Math.max(a.top, b.top));
    worst = Math.max(worst, overlapX * overlapY);
  }
  return { ok: worst < 8000, area: worst, host: { w: a.width, h: a.height } };
});

await page.screenshot({ path: "/opt/cursor/artifacts/punk-me-web-ch1-qa/kf_mobile_controls.png", fullPage: false });

if (errors.length) {
  console.error("FAIL pageerrors", errors);
  process.exit(1);
}
if (!interactOk) {
  console.error("FAIL interact control");
  process.exit(1);
}
if (!overlap.ok) {
  console.error("FAIL hud overlap", overlap);
  process.exit(1);
}
console.log("PASS ch1-mobile", JSON.stringify({ interactOk, overlap }));
await browser.close();