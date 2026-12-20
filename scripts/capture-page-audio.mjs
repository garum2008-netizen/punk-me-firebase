/**
 * Playwright's video is silent. Record the game's master Web Audio bus
 * (AudioManager limiter output) plus HTML Audio fallbacks when needed.
 */
import { spawnSync } from "node:child_process";
import fs from "node:fs";

export const AUDIO_INIT = `(() => {
  if (window.__punkAudioReady) return;
  window.__punkAudioReady = true;
  const chunks = [];
  let rec = null;
  let masterRecorder = false;
  function startRecorder(stream, opts = {}) {
    if (!stream) return;
    const wantMaster = !!opts.master;
    if (rec && masterRecorder && !wantMaster) return;
    if (rec && wantMaster) {
      try { rec.stop(); } catch (_) {}
      rec = null;
      chunks.length = 0;
    }
    if (rec) return;
    try { rec = new MediaRecorder(stream); }
    catch (_) { return; }
    masterRecorder = wantMaster;
    rec.ondataavailable = (e) => { if (e.data && e.data.size) chunks.push(e.data); };
    try { rec.start(250); } catch (_) {}
  }
  const tryMaster = () => startRecorder(window.__punkAudioRecordStream, { master: true });
  window.addEventListener("punk-audio-record-ready", tryMaster);
  let polls = 0;
  const pollRec = setInterval(() => {
    tryMaster();
    if ((rec && masterRecorder) || ++polls > 240) clearInterval(pollRec);
  }, 250);
  window.__punkAudioStop = () => new Promise((resolve) => {
    const finish = async () => {
      if (!chunks.length) { resolve(null); return; }
      const blob = new Blob(chunks, { type: rec.mimeType || "audio/webm" });
      const buf = new Uint8Array(await blob.arrayBuffer());
      let bin = "";
      for (let i = 0; i < buf.length; i += 8192) {
        bin += String.fromCharCode.apply(null, buf.subarray(i, i + 8192));
      }
      resolve({ mime: blob.type || "audio/webm", b64: btoa(bin) });
    };
    if (rec.state === "inactive") { finish(); return; }
    rec.addEventListener("stop", () => { finish(); }, { once: true });
    try { rec.requestData(); } catch (_) {}
    try { rec.stop(); } catch (_) { resolve(null); }
  });
})();`;

export const CAPTURE_BOOT_INIT = `(() => {
  const root = document.documentElement;
  if (root) root.dataset.cleanCapture = "1";
  localStorage.setItem("punkme_lang", "ru");
  localStorage.setItem("punkme_voice_mute", "0");
  localStorage.setItem("punkme_howto_seen", "1");
  localStorage.setItem("punkme_audio_v1", JSON.stringify({
    music: 0.42, speech: 0.92, sfx: 0.58, muted: false, temporaryVoice: false
  }));
})();`;

export function writeCapture(captured, dest) {
  if (!captured?.b64) return false;
  fs.writeFileSync(dest, Buffer.from(captured.b64, "base64"));
  return fs.statSync(dest).size > 200;
}

export function muxVideoAudio(videoPath, audioPath, destPath) {
  const isMp4 = destPath.toLowerCase().endsWith(".mp4");
  const args = ["-y", "-i", videoPath, "-i", audioPath, "-map", "0:v:0", "-map", "1:a:0", "-shortest"];
  if (isMp4) {
    args.push(
      "-c:v", "libx264", "-preset", "fast", "-crf", "20", "-pix_fmt", "yuv420p", "-r", "30",
      "-c:a", "aac", "-b:a", "192k", "-ar", "48000", "-ac", "2"
    );
  } else {
    args.push("-c:v", "copy", "-c:a", "libopus");
  }
  args.push(destPath);
  const result = spawnSync("ffmpeg", args, { encoding: "utf8" });
  return result.status === 0 && fs.existsSync(destPath);
}

function ffText(result) {
  return `${result.stdout || ""}\n${result.stderr || ""}`;
}

function num(text, patterns, fallback) {
  for (const re of patterns) {
    const m = text.match(re);
    if (m && Number.isFinite(Number(m[1]))) return Number(m[1]);
  }
  return fallback;
}

export function analyzeAudioMetrics(file) {
  const probe = spawnSync("ffprobe", [
    "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", file
  ], { encoding: "utf8" });
  const durationSec = num(ffText(probe), [/([\d.]+)/], 0);

  const vol = spawnSync("ffmpeg", [
    "-hide_banner", "-i", file, "-af", "volumedetect", "-f", "null", "-"
  ], { encoding: "utf8" });
  const volText = ffText(vol);
  const meanDb = num(volText, [/mean_volume:\s*(-?[\d.]+)\s*dB/], -120);
  const peakDb = num(volText, [/max_volume:\s*(-?[\d.]+)\s*dB/], -120);
  const rmsDb = meanDb;

  const astats = spawnSync("ffmpeg", [
    "-hide_banner", "-i", file,
    "-af", "astats=metadata=1:reset=1:length=0.05,ametadata=print:file=-",
    "-f", "null", "-"
  ], { encoding: "utf8" });
  const astatsText = ffText(astats);
  const clipCount = Math.round(num(astatsText, [
    /Number of samples clipped:\s*([\d.]+)/,
    /Overall\.Number of clipping events:\s*([\d.]+)/
  ], peakDb >= -0.1 ? 1 : 0));

  const ebur = spawnSync("ffmpeg", [
    "-hide_banner", "-i", file, "-af", "ebur128", "-f", "null", "-"
  ], { encoding: "utf8" });
  const eburText = ffText(ebur);
  const eburPeakLufs = num(eburText, [
    /Peak:\s*(-?[\d.]+)\s*dBFS/,
    /Peak:\s*(-?[\d.]+)\s*LUFS/
  ], peakDb);

  const band = spawnSync("ffmpeg", [
    "-hide_banner", "-i", file,
    "-af", "highpass=f=65,lowpass=f=150,volumedetect", "-f", "null", "-"
  ], { encoding: "utf8" });
  const bandText = ffText(band);
  const band65_150RmsDb = num(bandText, [/mean_volume:\s*(-?[\d.]+)\s*dB/], -120);

  return {
    durationSec,
    meanDb,
    rmsDb,
    peakDb,
    clipCount,
    eburPeakLufs,
    band65_150RmsDb
  };
}

export function audioMeanDb(file) {
  return analyzeAudioMetrics(file).meanDb;
}