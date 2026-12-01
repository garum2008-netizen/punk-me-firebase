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
  function startRecorder(stream) {
    if (!stream || rec) return;
    try { rec = new MediaRecorder(stream); }
    catch (_) { return; }
    rec.ondataavailable = (e) => { if (e.data && e.data.size) chunks.push(e.data); };
    try { rec.start(250); } catch (_) {}
  }
  const tryMaster = () => startRecorder(window.__punkAudioRecordStream);
  window.addEventListener("punk-audio-record-ready", tryMaster);
  tryMaster();
  const AC = window.AudioContext || window.webkitAudioContext;
  if (!rec && AC && typeof MediaRecorder !== "undefined" && typeof window.Audio === "function") {
    const ctx = new AC();
    const mix = ctx.createGain();
    mix.gain.value = 1;
    const dest = ctx.createMediaStreamDestination();
    mix.connect(dest);
    const Orig = window.Audio;
    const origPlay = Orig.prototype.play;
    Orig.prototype.play = function (...args) {
      try { ctx.resume(); } catch (_) {}
      return origPlay.apply(this, args);
    };
    function AudioProxy(...args) {
      const el = new Orig(...args);
      try {
        const src = ctx.createMediaElementSource(el);
        src.connect(mix);
      } catch (_) {}
      return el;
    }
    AudioProxy.prototype = Orig.prototype;
    window.Audio = AudioProxy;
    startRecorder(dest.stream);
  }
  if (!rec) {
    window.__punkAudioStop = async () => null;
    return;
  }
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

export function audioMeanDb(file) {
  const result = spawnSync("ffmpeg", [
    "-i", file, "-af", "volumedetect", "-f", "null", "-"
  ], { encoding: "utf8" });
  const text = `${result.stdout || ""}\n${result.stderr || ""}`;
  const match = text.match(/mean_volume:\s*(-?[\d.]+)\s*dB/);
  return match ? Number(match[1]) : null;
}

export function analyzeAudioMetrics(file) {
  const astats = spawnSync("ffmpeg", [
    "-hide_banner", "-i", file,
    "-af", "astats=metadata=1:reset=1,ametadata=print:file=-",
    "-f", "null", "-"
  ], { encoding: "utf8" });
  const ebur = spawnSync("ffmpeg", [
    "-hide_banner", "-i", file,
    "-filter_complex", "ebur128=framelog=verbose",
    "-f", "null", "-"
  ], { encoding: "utf8" });
  const band = spawnSync("ffmpeg", [
    "-hide_banner", "-i", file,
    "-af", "bandpass=f=100:width_type=o:w=70,astats=metadata=1:reset=1,ametadata=print:file=-",
    "-f", "null", "-"
  ], { encoding: "utf8" });
  const full = `${astats.stderr || ""}\n${astats.stdout || ""}`;
  const eburText = `${ebur.stderr || ""}\n${ebur.stdout || ""}`;
  const bandText = `${band.stderr || ""}\n${band.stdout || ""}`;
  const vol = spawnSync("ffmpeg", ["-i", file, "-af", "volumedetect", "-f", "null", "-"], { encoding: "utf8" });
  const volText = `${vol.stderr || ""}\n${vol.stdout || ""}`;
  const peakDb = Number((volText.match(/max_volume:\s*(-?[\d.]+)\s*dB/) || [])[1]);
  const maxClip = Number((full.match(/Number of clips:\s*(\d+)/) || volText.match(/n_samples:\s*(\d+)/) || [])[1]);
  const truePeak = Number((eburText.match(/Peak:\s*(-?[\d.]+)\s*LUFS/) || [])[1]);
  const l65 = Number((bandText.match(/RMS level dB:\s*(-?[\d.]+)/) || [])[1]);
  const probe = spawnSync("ffprobe", [
    "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", file
  ], { encoding: "utf8" });
  const duration = Number((probe.stdout || "").trim());
  return {
    durationSec: Number.isFinite(duration) ? duration : null,
    peakDb: Number.isFinite(peakDb) ? peakDb : null,
    clipCount: Number.isFinite(maxClip) ? maxClip : null,
    eburPeakLufs: Number.isFinite(truePeak) ? truePeak : null,
    band65_150RmsDb: Number.isFinite(l65) ? l65 : null,
    meanDb: audioMeanDb(file)
  };
}