#!/usr/bin/env node
/** Cold open must not run before character is chosen (regression for char-select blocker). */
import { chromium } from "playwright";

const base = process.env.PUNK_BASE || "http://127.0.0.1:3456";
const browser = await chromium.launch();
const page = await browser.newPage();
await page.goto(`${base}/?solo=1&v=cold-gate`, { waitUntil: "domcontentloaded" });
await page.waitForTimeout(2000);
const state = await page.evaluate(() => ({
  charActive: document.getElementById("charSelect")?.classList.contains("active"),
  crawlActive: document.getElementById("chapterCrawl")?.classList.contains("active"),
  msIntro: document.getElementById("chapterCrawl")?.classList.contains("ms-intro")
}));
await browser.close();
if (state.charActive && state.crawlActive && state.msIntro) {
  console.error("FAIL cold open blocks char select", state);
  process.exit(1);
}
console.log("PASS cold open gated before char pick", state);