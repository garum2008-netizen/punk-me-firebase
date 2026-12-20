#!/usr/bin/env node
/**
 * Locally testable auth UX (no live Google popup).
 */
import { chromium } from "playwright";
import { authErrorMessage } from "../js/account-auth.mjs";

globalThis.window = globalThis.window || {};
globalThis.window.t = k => k;

const codes = [
  ["auth/popup-closed-by-user", authErrorMessage("auth/popup-closed-by-user")],
  ["auth/unauthorized-domain", authErrorMessage("auth/unauthorized-domain")],
  ["auth/operation-not-allowed", authErrorMessage("auth/operation-not-allowed")]
];
for (const [code, msg] of codes) {
  if (!msg || msg === "auth_err_generic") {
    console.error("FAIL generic message for", code, msg);
    process.exit(1);
  }
  console.log("PASS message", code);
}

const base = process.env.PUNK_BASE || "http://127.0.0.1:3456";
const browser = await chromium.launch();
const page = await browser.newPage();
await page.goto(`${base}/?solo=1#account`, { waitUntil: "domcontentloaded" });
await page.waitForFunction(() => typeof window.__punkOnGoogleSignInClick === "function", { timeout: 60000 });
await page.evaluate(() => document.getElementById("accountModal")?.classList.add("active"));
const hasConflictUi = await page.evaluate(() => !!document.getElementById("accountConflictDialog"));
if (!hasConflictUi) {
  console.error("FAIL missing conflict dialog");
  process.exit(1);
}
const ownerConstant = await page.evaluate(() => {
  try {
    return typeof OWNER_EMAIL !== "undefined";
  } catch {
    return false;
  }
});
if (ownerConstant) {
  console.error("FAIL OWNER_EMAIL still exposed");
  process.exit(1);
}
const isOwnerAnon = await page.evaluate(async () => {
  await new Promise(r => setTimeout(r, 300));
  return window.isOwner === false;
});
if (!isOwnerAnon) {
  console.error("FAIL anonymous should not be owner");
  process.exit(1);
}
console.log("PASS conflict dialog UI");
console.log("PASS no OWNER_EMAIL global");
console.log("PASS anonymous isOwner false");
await browser.close();
console.log("auth local checks OK");