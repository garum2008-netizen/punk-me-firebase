#!/usr/bin/env node
/**
 * Auth error copy regression (no Firebase network).
 */
import { authErrorMessage } from "../js/account-auth.mjs";

const cases = [
  ["auth/popup-closed-by-user", false, "popup_closed"],
  ["auth/unauthorized-domain", false, "unauthorized"],
  ["auth/operation-not-allowed", false, "providers_disabled"],
  ["auth/operation-not-allowed", true, "email_unavailable"]
];

let failed = 0;
globalThis.window = globalThis.window || {};
globalThis.window.t = key => {
  const map = {
    auth_err_popup_closed: "POPUP_CLOSED",
    auth_err_unauthorized_domain: "UNAUTHORIZED",
    auth_err_providers_disabled: "PROVIDERS_OFF",
    auth_err_email_unavailable: "EMAIL_OFF",
    auth_err_generic: "GENERIC"
  };
  return map[key] || key;
};

for (const [code, emailForm, expect] of cases) {
  const msg = authErrorMessage(code, { emailForm });
  const ok =
    (expect === "popup_closed" && msg.includes("POPUP_CLOSED")) ||
    (expect === "unauthorized" && msg.includes("UNAUTHORIZED")) ||
    (expect === "providers_disabled" && msg.includes("PROVIDERS_OFF")) ||
    (expect === "email_unavailable" && msg.includes("EMAIL_OFF"));
  if (!ok) {
    console.error("FAIL", code, emailForm, "got", msg);
    failed += 1;
  } else {
    console.log("PASS", code, emailForm);
  }
}

if (failed) process.exit(1);
console.log("auth messages OK");