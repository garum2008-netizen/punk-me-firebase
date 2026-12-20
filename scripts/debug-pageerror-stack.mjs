#!/usr/bin/env node
import { chromium } from "playwright";

const base = process.env.PUNK_BASE || "http://127.0.0.1:3456";
const browser = await chromium.launch();
const page = await browser.newPage();
page.on("pageerror", err => {
  console.error("PAGEERROR:", err.message);
  console.error(err.stack || "(no stack)");
});
await page.goto(`${base}/?solo=1&v=debug-err`, { waitUntil: "domcontentloaded" });
await page.waitForSelector("#charSelectConfirm", { timeout: 60000 });
await page.click('.char-pick[data-id="cobalt"]');
await page.click("#charSelectConfirm");
await page.waitForFunction(() => window.__playerLoaded, { timeout: 120000 });
// fast-forward onboarding-like state then reload
await page.evaluate(() => {
  window.me.onboarding = { step: 8, progress: {}, done: true, paid: {
    move: true, go_street: true, talk_razor: true, visit_cemetery: true,
    win_fight: true, shop_buy: true, room_decor: true, city_build: true
  }};
  window.me.location = "city";
  window.me.cityPlots = [{ id: "stall", kind: "stall", x: 0.2, z: 3.1 }];
  window.saveMe?.();
});
await page.reload({ waitUntil: "domcontentloaded" });
await page.waitForFunction(() => window.__playerLoaded, { timeout: 120000 });
await page.waitForTimeout(2000);
await page.locator('#navQuick button[onclick*="goLocation(\'street\')"]').click().catch(() => {});
await page.waitForTimeout(3000);
await browser.close();