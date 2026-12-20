#!/usr/bin/env node
/**
 * Three consecutive Chapter 1 journey runs — exit non-zero on any failure.
 */
import { spawnSync } from "node:child_process";
import fs from "node:fs";

const base = process.env.PUNK_BASE || "http://127.0.0.1:3456";
const outDir = "/opt/cursor/artifacts/punk-me-web-ch1-qa";
fs.mkdirSync(outDir, { recursive: true });

const unit = [
  ["lint", "node scripts/smoke-check.js"],
  ["auth-messages", "node scripts/test-auth-messages.mjs"],
  ["controls", "node scripts/test-controls-physical.mjs"],
  ["ms-cold-gate", "node scripts/test-missing-signal-boot-gate.mjs"],
  ["ms-portal", "node scripts/test-ms-portal-reconcile.mjs"],
  ["auth-local", "node scripts/test-auth-google-local.mjs"],
  ["audio-gate", "node scripts/test-audio-tone-gate.mjs"]
];

for (const [name, cmd] of unit) {
  const t0 = Date.now();
  const r = spawnSync(cmd, { shell: true, env: { ...process.env, PUNK_BASE: base }, encoding: "utf8" });
  const ms = Date.now() - t0;
  if (r.status !== 0) {
    console.error(`FAIL unit ${name} in ${ms}ms\n`, r.stdout, r.stderr);
    process.exit(1);
  }
  console.log(`PASS unit ${name} (${ms}ms)`);
}

const runs = [];
for (let i = 1; i <= 3; i++) {
  const t0 = Date.now();
  const r = spawnSync("node scripts/test-chapter1-journey.mjs", {
    shell: true,
    env: { ...process.env, PUNK_BASE: base, CH1_OUT: `${outDir}/run${i}` },
    encoding: "utf8"
  });
  const ms = Date.now() - t0;
  const pass = r.status === 0;
  runs.push({ run: i, pass, ms, tail: (r.stdout || r.stderr || "").split("\n").slice(-8).join("\n") });
  console.log(pass ? `PASS journey ${i}/3 (${ms}ms)` : `FAIL journey ${i}/3 (${ms}ms)`);
  if (!pass) {
    fs.writeFileSync(`${outDir}/journey_fail_run${i}.log`, `${r.stdout}\n${r.stderr}`);
    process.exit(1);
  }
}

const mob = spawnSync("node scripts/test-chapter1-mobile.mjs", {
  shell: true,
  env: { ...process.env, PUNK_BASE: base },
  encoding: "utf8"
});
if (mob.status !== 0) {
  console.error("FAIL mobile\n", mob.stdout, mob.stderr);
  process.exit(1);
}
console.log("PASS mobile E2E");

fs.writeFileSync(`${outDir}/triple_run_results.json`, JSON.stringify({ runs, mobile: "pass", at: new Date().toISOString() }, null, 2));
console.log("CH1 ACCEPTANCE PASS (3/3 journeys)");