/**
 * PUNK ME — Web Audio manager (music / speech / SFX).
 * Integrator API: playLine, stopSpeech, setLocationMusic, playSfx, unlockAudio.
 */

const STORAGE_KEY = "punkme_audio_v1";
const DUCK_DB = -12;
const DUCK_LINEAR = Math.pow(10, DUCK_DB / 20);
const CROSSFADE_SEC = 1.8;
const MUSIC_HPF_HZ = 138;
const SFX_HPF_HZ = 105;
const AMBIENT_SLOT_GAIN = 0.34;
const JUKEBOX_SLOT_GAIN = 0.48;

const DEFAULTS = {
  music: 0.4,
  speech: 0.9,
  sfx: 0.62,
  muted: false,
  temporaryVoice: false
};

const MUSIC_BUCKETS = new Set([
  "home",
  "street",
  "cemetery",
  "city",
  "roof",
  "construction",
  "castle"
]);

const LOC_TO_MUSIC = {
  room: "home",
  kitchen: "home",
  toilet: "home",
  elevator: "home",
  street: "street",
  cemetery: "cemetery",
  city: "city",
  roof: "roof",
  parkour: "roof",
  construction: "construction",
  castle: "castle"
};

const SFX_NAMES = new Set([
  "interact",
  "quest_received",
  "quest_complete",
  "reward_coins",
  "error",
  "ui_click",
  "footstep"
]);

let instance = null;

function prefersMp3() {
  if (typeof document === "undefined") return false;
  const a = document.createElement("audio");
  if (!a.canPlayType) return true;
  const ogg = a.canPlayType('audio/ogg; codecs="vorbis"');
  return !ogg || ogg === "no";
}

function ext() {
  return prefersMp3() ? "mp3" : "ogg";
}

function clamp01(n, fallback) {
  const v = Number(n);
  if (Number.isNaN(v)) return fallback;
  return Math.max(0, Math.min(1, v));
}

function langKey(lang) {
  const l = (lang || (typeof getLanguage === "function" ? getLanguage() : "en")).toLowerCase();
  if (l === "ru" || l === "da") return l;
  return "en";
}

export function createAudioManager() {
  const bus = new EventTarget();
  let ctx = null;
  let unlocked = false;
  let settings = { ...DEFAULTS };
  let voiceManifest = { version: 1, lines: {} };
  let manifestLoaded = false;

  const masterGain = { node: null };
  const channel = {
    music: { gain: null, hpf: null, duck: null },
    speech: { gain: null },
    sfx: { gain: null, hpf: null }
  };

  let musicA = null;
  let musicB = null;
  let musicActive = "a";
  let currentMusicKey = null;
  let musicTimer = 0;
  let musicRequest = 0;
  let ducking = false;
  let limiter = null;
  let outputBus = null;
  let recordDest = null;
  let speechAnalyser = null;
  let meterRaf = 0;

  const buffers = new Map();
  const speechQueue = [];
  let speechToken = 0;
  let intro = null;
  let activeSpeech = null;
  let voicesReady = false;
  const voiceAvailability = { ru: "unknown", en: "unknown", da: "unknown" };

  function loadStorage() {
    try {
      const raw = localStorage.getItem(STORAGE_KEY);
      if (!raw) return;
      const parsed = JSON.parse(raw);
      applySettings(parsed, false);
    } catch (e) {}
  }

  function saveStorage() {
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(exportSettings()));
    } catch (e) {}
  }

  function applySettings(partial, persist = true) {
    if (!partial || typeof partial !== "object") return;
    settings.music = clamp01(partial.music, settings.music);
    settings.speech = clamp01(partial.speech, settings.speech);
    settings.sfx = clamp01(partial.sfx, settings.sfx);
    if (typeof partial.muted === "boolean") settings.muted = partial.muted;
    if (typeof partial.temporaryVoice === "boolean") settings.temporaryVoice = partial.temporaryVoice;
    syncGains();
    if (persist) saveStorage();
    syncPlayerSettingsBlob();
  }

  function exportSettings() {
    return {
      music: settings.music,
      speech: settings.speech,
      sfx: settings.sfx,
      muted: settings.muted,
      temporaryVoice: settings.temporaryVoice
    };
  }

  function syncPlayerSettingsBlob() {
    if (!window.me) return;
    window.me.settings = window.me.settings || {};
    window.me.settings.audio = exportSettings();
  }

  function ensureGraph() {
    if (!ctx) {
      const AC = window.AudioContext || window.webkitAudioContext;
      if (!AC) return false;
      ctx = new AC();
      masterGain.node = ctx.createGain();
      channel.music.gain = ctx.createGain();
      channel.music.hpf = ctx.createBiquadFilter();
      channel.music.hpf.type = "highpass";
      channel.music.hpf.frequency.value = MUSIC_HPF_HZ;
      channel.music.hpf.Q.value = 0.65;
      channel.music.duck = ctx.createGain();
      channel.speech.gain = ctx.createGain();
      channel.sfx.gain = ctx.createGain();
      channel.sfx.hpf = ctx.createBiquadFilter();
      channel.sfx.hpf.type = "highpass";
      channel.sfx.hpf.frequency.value = SFX_HPF_HZ;
      channel.sfx.hpf.Q.value = 0.6;
      channel.music.gain.connect(channel.music.hpf);
      channel.music.hpf.connect(channel.music.duck);
      channel.music.duck.connect(masterGain.node);
      channel.speech.gain.connect(masterGain.node);
      channel.sfx.gain.connect(channel.sfx.hpf);
      channel.sfx.hpf.connect(masterGain.node);
      limiter = ctx.createDynamicsCompressor();
      limiter.threshold.value = -18;
      limiter.knee.value = 8;
      limiter.ratio.value = 8;
      limiter.attack.value = 0.006;
      limiter.release.value = 0.12;
      outputBus = ctx.createGain();
      outputBus.gain.value = 0.82;
      masterGain.node.connect(limiter);
      limiter.connect(outputBus);
      outputBus.connect(ctx.destination);
      recordDest = ctx.createMediaStreamDestination();
      outputBus.connect(recordDest);
      window.__punkAudioRecordStream = recordDest.stream;
      window.__punkAudioTap = outputBus;
      window.dispatchEvent(new Event("punk-audio-record-ready"));
      channel.music.duck.gain.value = 1;
      speechAnalyser = ctx.createAnalyser();
      speechAnalyser.fftSize = 256;
      speechAnalyser.smoothingTimeConstant = 0.72;
      syncGains();
    }
    return true;
  }

  function stopSpeechMeter() {
    if (meterRaf) cancelAnimationFrame(meterRaf);
    meterRaf = 0;
    bus.dispatchEvent(new CustomEvent("speechMeter", { detail: { level: 0 } }));
  }

  function startSpeechMeter() {
    stopSpeechMeter();
    if (!speechAnalyser) return;
    const data = new Uint8Array(speechAnalyser.frequencyBinCount);
    const tick = () => {
      if (!activeSpeech) {
        stopSpeechMeter();
        return;
      }
      speechAnalyser.getByteFrequencyData(data);
      let sum = 0;
      for (let i = 0; i < data.length; i++) sum += data[i];
      const level = Math.min(1, sum / data.length / 88);
      bus.dispatchEvent(new CustomEvent("speechMeter", { detail: { level } }));
      meterRaf = requestAnimationFrame(tick);
    };
    meterRaf = requestAnimationFrame(tick);
  }

  function softOscType(type) {
    if (type === "square" || type === "sawtooth") return "triangle";
    return type === "triangle" ? "triangle" : "sine";
  }

  /** Short UI/world blips only — no continuous oscillators. */
  function playProceduralTone({ frequency = 440, type = "sine", duration = 0.12, peak = 0.045 } = {}) {
    if (!unlocked || settings.muted) return;
    if (!ensureGraph()) return;
    const t0 = ctx.currentTime;
    const osc = ctx.createOscillator();
    const g = ctx.createGain();
    osc.type = softOscType(type);
    osc.frequency.value = Math.max(120, Math.min(frequency, 2200));
    const attack = Math.min(0.028, duration * 0.35);
    const release = Math.min(0.14, duration * 0.55);
    const p = Math.min(Math.max(peak, 0.0001), 0.055);
    g.gain.setValueAtTime(0, t0);
    g.gain.linearRampToValueAtTime(p, t0 + attack);
    g.gain.linearRampToValueAtTime(0, t0 + duration + release);
    osc.connect(g);
    g.connect(channel.sfx.gain);
    osc.start(t0);
    osc.stop(t0 + duration + release + 0.04);
  }

  function syncGains() {
    const m = settings.muted ? 0 : 1;
    const captureBoost = typeof window !== "undefined" && window.__punkIsCleanCapture?.() ? 1.05 : 1;
    if (masterGain.node) masterGain.node.gain.value = m * captureBoost;
    if (outputBus?.gain) outputBus.gain.value = captureBoost > 1 ? 0.88 : 0.82;
    const musicMul = captureBoost > 1 ? 1.12 : 1;
    if (channel.music.gain) channel.music.gain.gain.value = intro ? 0 : settings.music * musicMul;
    if (intro?.musicGain) intro.musicGain.gain.value = settings.music * 0.55;
    if (channel.speech.gain) channel.speech.gain.gain.value = settings.speech;
    if (channel.sfx.gain) channel.sfx.gain.gain.value = settings.sfx * Math.min(musicMul, 1.08);
  }

  function rampDuck(on) {
    if (!ctx || !channel.music.duck) return;
    const t = ctx.currentTime;
    const target = on ? DUCK_LINEAR : 1;
    ducking = on;
    channel.music.duck.gain.cancelScheduledValues(t);
    channel.music.duck.gain.setValueAtTime(channel.music.duck.gain.value, t);
    channel.music.duck.gain.linearRampToValueAtTime(target, t + 0.35);
  }

  function unlockAudio() {
    if (!ensureGraph()) return Promise.resolve(false);
    // Synchronous silent blip — required for Safari / WebKit user-gesture unlock.
    try {
      const buffer = ctx.createBuffer(1, 1, 22050);
      const blip = ctx.createBufferSource();
      blip.buffer = buffer;
      blip.connect(masterGain.node);
      blip.start(0);
    } catch (e) {}
    try {
      const tag = new Audio(`assets/audio/sfx/ui_click.${ext()}`);
      tag.volume = 0.02;
      const p = tag.play();
      if (p && typeof p.catch === "function") p.catch(() => {});
    } catch (e) {}
    const resume = ctx.state === "suspended" ? ctx.resume() : Promise.resolve();
    return resume.then(() => {
      unlocked = ctx.state === "running";
      if (unlocked && !manifestLoaded) loadVoiceManifest();
      return unlocked;
    }).catch(() => {
      unlocked = false;
      return false;
    });
  }

  function isUnlocked() {
    return unlocked && ctx && ctx.state === "running";
  }

  async function loadVoiceManifest() {
    if (manifestLoaded) return voiceManifest;
    try {
      const res = await fetch("assets/audio/voice/manifest.json");
      if (res.ok) voiceManifest = await res.json();
    } catch (e) {}
    manifestLoaded = true;
    refreshVoiceAvailability();
    return voiceManifest;
  }

  function refreshVoiceAvailability() {
    const langs = ["ru", "en", "da"];
    const lines = voiceManifest?.lines || {};
    const hasManifestLine = langs.some(l =>
      Object.values(lines).some(entry => entry && entry[l])
    );
    const synth = window.speechSynthesis;
    const voices = synth ? synth.getVoices() : [];
    for (const l of langs) {
      const manifestOk = Object.values(lines).some(entry => entry?.[l]);
      const synthOk = voices.some(v => (v.lang || "").toLowerCase().startsWith(l));
      if (manifestOk) voiceAvailability[l] = "recorded";
      else if (synthOk) voiceAvailability[l] = "synth";
      else voiceAvailability[l] = "none";
    }
    if (!hasManifestLine && !voices.length && synth) {
      synth.onvoiceschanged = () => {
        voicesReady = true;
        refreshVoiceAvailability();
        bus.dispatchEvent(new CustomEvent("voiceschanged", { detail: { ...voiceAvailability } }));
      };
    } else {
      voicesReady = true;
    }
    bus.dispatchEvent(new CustomEvent("voiceschanged", { detail: { ...voiceAvailability } }));
  }

  function getVoiceAvailability() {
    return { ...voiceAvailability };
  }

  function resolveLineUrl(id, lang, characterId) {
    const lk = langKey(lang);
    if (characterId === "angelina") {
      const clipFn = typeof window !== "undefined" && window.AngelinaVoice?.clipUrlForLang;
      if (typeof clipFn === "function") {
        const candidateUrl = clipFn(id, lk);
        if (candidateUrl) return candidateUrl;
      }
    }
    const entry = voiceManifest?.lines?.[id];
    if (entry?.[lk]) return `assets/audio/${entry[lk].replace(/^\//, "")}`;
    return `assets/audio/voice/${lk}/${id}.${ext()}`;
  }

  async function decodeUrl(url) {
    if (buffers.has(url)) return buffers.get(url);
    const res = await fetch(url);
    if (!res.ok) throw new Error(`audio fetch ${url}`);
    const ab = await res.arrayBuffer();
    const buf = await ctx.decodeAudioData(ab);
    buffers.set(url, buf);
    return buf;
  }

  function musicUrl(bucket) {
    return `assets/audio/music/music_${bucket}.${ext()}`;
  }

  function stopMusicSlot(slot) {
    if (!slot?.source) return;
    try {
      slot.source.stop();
    } catch (e) {}
    slot.source = null;
    slot.gain = null;
  }

  function stopAllMusicSlots() {
    clearTimeout(musicTimer);
    musicTimer = 0;
    if (musicA) stopMusicSlot(musicA);
    if (musicB) stopMusicSlot(musicB);
  }

  async function startMusicOnSlot(slot, bucket, fadeIn, request, jukebox) {
    const url = musicUrl(bucket);
    let buf;
    try {
      buf = await decodeUrl(url);
    } catch (e) {
      console.warn("music load failed", bucket, e);
      return;
    }
    if (request !== musicRequest) return;
    const src = ctx.createBufferSource();
    src.buffer = buf;
    src.loop = true;
    const g = ctx.createGain();
    const target = jukebox ? JUKEBOX_SLOT_GAIN : AMBIENT_SLOT_GAIN;
    g.gain.value = fadeIn ? 0 : target;
    src.connect(g);
    g.connect(channel.music.gain);
    src.start();
    if (fadeIn) {
      const t = ctx.currentTime;
      g.gain.linearRampToValueAtTime(target, t + CROSSFADE_SEC);
    }
    slot.source = src;
    slot.gain = g;
  }

  async function setLocationMusic(locOrBucket, { jukebox = false } = {}) {
    if (!unlocked) return;
    if (!ensureGraph()) return;
    const bucket = MUSIC_BUCKETS.has(locOrBucket)
      ? locOrBucket
      : LOC_TO_MUSIC[locOrBucket] || "home";
    const key = jukebox ? "jukebox:" + bucket : "ambient";
    if (key === currentMusicKey && (musicA?.source || musicB?.source || musicTimer)) return;
    currentMusicKey = key;
    clearTimeout(musicTimer);
    musicTimer = 0;
    const request = ++musicRequest;

    if (!musicA) musicA = { source: null, gain: null };
    if (!musicB) musicB = { source: null, gain: null };

    const incoming = musicActive === "a" ? musicB : musicA;
    const outgoing = musicActive === "a" ? musicA : musicB;
    musicActive = musicActive === "a" ? "b" : "a";

    await startMusicOnSlot(incoming, bucket, true, request, jukebox);
    if (request !== musicRequest) return;

    if (outgoing?.source && outgoing.gain) {
      const t = ctx.currentTime;
      outgoing.gain.gain.cancelScheduledValues(t);
      outgoing.gain.gain.setValueAtTime(outgoing.gain.gain.value, t);
      outgoing.gain.gain.linearRampToValueAtTime(0, t + CROSSFADE_SEC);
      const old = outgoing.source;
      setTimeout(() => {
        try {
          old.stop();
        } catch (e) {}
      }, CROSSFADE_SEC * 1000 + 50);
      outgoing.source = null;
    }
  }

  function stopIntroAudio() {
    const playback = intro;
    intro = null;
    for (const source of playback?.sources || []) source.stop();
    playback?.musicGain?.disconnect();
    syncGains();
  }

  async function startIntroAudio(lang) {
    stopIntroAudio();
    const playback = { sources: [] };
    const unlocking = unlockAudio();
    intro = playback;
    stopSpeech();
    syncGains();
    // Bound the wait for audio on slow connections. The crawl still starts without it.
    const music = decodeUrl("assets/audio/voice/intro/missing-signal-music.mp3");
    const voice = decodeUrl(`assets/audio/voice/intro/missing-signal-${langKey(lang)}.mp3`);
    let timeout;
    const tracks = await Promise.race([
      Promise.allSettled([music, voice, unlocking]),
      new Promise(resolve => { timeout = setTimeout(() => resolve([]), 12000); })
    ]);
    clearTimeout(timeout);
    if (intro !== playback || !ctx || ctx.state !== "running") return 0;
    const when = ctx.currentTime + 0.05;
    let duration = 0;
    playback.musicGain = ctx.createGain();
    playback.musicGain.connect(channel.music.gain);
    stopAllMusicSlots();
    syncGains();
    const outputs = [playback.musicGain, channel.speech.gain];
    for (let index = 0; index < outputs.length; index++) {
      const buffer = tracks[index]?.value;
      if (!buffer) continue;
      const source = ctx.createBufferSource();
      source.buffer = buffer;
      source.connect(outputs[index]);
      source.start(when);
      playback.sources.push(source);
      duration = Math.max(duration, buffer.duration);
    }
    return duration;
  }

  async function playSfx(name) {
    if (!SFX_NAMES.has(name)) return;
    if (!unlocked || settings.muted) return;
    if (!ensureGraph()) return;
    const url = `assets/audio/sfx/${name}.${ext()}`;
    try {
      const buf = await decodeUrl(url);
      const src = ctx.createBufferSource();
      src.buffer = buf;
      src.connect(channel.sfx.gain);
      src.start();
    } catch (e) {
      console.warn("sfx", name, e);
    }
  }

  function emitLineEvent(type, detail) {
    bus.dispatchEvent(new CustomEvent(type, { detail }));
  }

  function subtitleDurationMs(text) {
    return Math.max(2200, (text || "").length * 48);
  }

  function cancelActiveSpeech() {
    if (!activeSpeech) return;
    if (activeSpeech.utterance && window.speechSynthesis) {
      try {
        window.speechSynthesis.cancel();
      } catch (e) {}
    }
    if (activeSpeech.timeout) clearTimeout(activeSpeech.timeout);
    if (activeSpeech.audio) {
      try {
        activeSpeech.audio.stop();
      } catch (e) {}
    }
    stopSpeechMeter();
    activeSpeech = null;
  }

  function finishSpeechLine(handle, detail) {
    if (!activeSpeech || activeSpeech.handle !== handle) return;
    cancelActiveSpeech();
    rampDuck(false);
    stopSpeechMeter();
    emitLineEvent("onLineEnd", detail);
    activeSpeech = null;
    drainSpeechQueue();
  }

  function drainSpeechQueue() {
    if (activeSpeech || !speechQueue.length) return;
    const job = speechQueue.shift();
    runSpeechJob(job);
  }

  async function runSpeechJob(job) {
    const token = ++speechToken;
    const handle = { id: job.id, token, cancel: () => {} };
    const detail = {
      id: job.id,
      subtitle: job.subtitle || "",
      lang: langKey(job.lang),
      characterId: job.characterId || null,
      group: job.group
    };
    emitLineEvent("onLineStart", detail);

    handle.cancel = () => {
      if (activeSpeech?.token !== token) return;
      cancelActiveSpeech();
      rampDuck(false);
      emitLineEvent("onLineEnd", detail);
      activeSpeech = null;
    };

    activeSpeech = { handle, token, detail };

    if (settings.muted) {
      const ms = subtitleDurationMs(job.subtitle);
      activeSpeech.timeout = setTimeout(() => finishSpeechLine(handle, detail), ms);
      rampDuck(true);
      return handle;
    }

    rampDuck(true);
    const url = job.url === null ? null : job.url || resolveLineUrl(job.id, job.lang, job.characterId);
    let played = false;
    try {
      const buf = await decodeUrl(url);
      if (activeSpeech?.token !== token) return handle;
      if (buf) {
        const src = ctx.createBufferSource();
        src.buffer = buf;
        if (speechAnalyser) {
          src.connect(speechAnalyser);
          speechAnalyser.connect(channel.speech.gain);
        } else {
          src.connect(channel.speech.gain);
        }
        src.onended = () => finishSpeechLine(handle, detail);
        if (job.segment) {
          const [offset, duration] = job.segment;
          src.start(0, offset, Math.min(duration, buf.duration - offset));
        } else {
          src.start();
        }
        activeSpeech.audio = src;
        startSpeechMeter();
        played = true;
      }
    } catch (e) {
      played = false;
    }

    if (activeSpeech?.token !== token) return handle;
    if (!played && (job.allowSynthetic || settings.temporaryVoice) && job.subtitle && window.speechSynthesis) {
      const u = new SpeechSynthesisUtterance(job.subtitle);
      u.lang = langKey(job.lang) === "da" ? "da-DK" : langKey(job.lang) === "ru" ? "ru-RU" : "en-US";
      const voices = window.speechSynthesis.getVoices();
      const match = voices.find(v => (v.lang || "").toLowerCase().startsWith(langKey(job.lang)));
      if (!match) {
        activeSpeech.timeout = setTimeout(() => finishSpeechLine(handle, detail), subtitleDurationMs(job.subtitle));
        return handle;
      }
      u.voice = match;
      u.pitch = job.pitch;
      u.rate = job.rate;
      u.volume = settings.speech;
      u.onend = () => finishSpeechLine(handle, detail);
      u.onerror = () => finishSpeechLine(handle, detail);
      activeSpeech.utterance = u;
      window.speechSynthesis.speak(u);
      return handle;
    }

    if (!played) {
      const ms = subtitleDurationMs(job.subtitle);
      activeSpeech.timeout = setTimeout(() => finishSpeechLine(handle, detail), ms);
    }
    return handle;
  }

  function playLine(id, opts = {}) {
    const job = {
      id: String(id),
      subtitle: opts.subtitle || "",
      lang: opts.lang,
      characterId: opts.characterId || null,
      url: opts.url,
      segment: opts.segment,
      pitch: opts.pitch || 1,
      rate: opts.rate || 1,
      group: opts.group,
      allowSynthetic: opts.allowSynthetic === true,
      onEnd: opts.onEnd
    };
    const handle = { id: job.id, cancel: () => {} };
    speechQueue.push(job);
    if (!activeSpeech) drainSpeechQueue();
    return handle;
  }

  function stopSpeech(group) {
    if (group) {
      for (let i = speechQueue.length - 1; i >= 0; i--) {
        if (speechQueue[i].group === group) speechQueue.splice(i, 1);
      }
      if (activeSpeech?.detail.group !== group) return;
    } else {
      speechQueue.length = 0;
    }
    speechToken++;
    if (activeSpeech) {
      const detail = activeSpeech.detail || { id: "", subtitle: "", lang: langKey() };
      cancelActiveSpeech();
      rampDuck(false);
      stopSpeechMeter();
      emitLineEvent("onLineEnd", detail);
      activeSpeech = null;
      if (group) drainSpeechQueue();
    }
  }

  function setMuted(m) {
    settings.muted = !!m;
    syncGains();
    saveStorage();
    if (settings.muted) stopSpeech();
  }

  function getMuted() {
    return settings.muted;
  }

  function setChannelVolume(which, v) {
    if (!(which in settings)) return;
    settings[which] = clamp01(v, settings[which]);
    syncGains();
    saveStorage();
  }

  function getChannelVolume(which) {
    return settings[which];
  }

  function setTemporaryVoice(on) {
    settings.temporaryVoice = !!on;
    saveStorage();
  }

  function getTemporaryVoice() {
    return settings.temporaryVoice;
  }

  function importFromPlayerSave(audio) {
    applySettings(audio, true);
  }

  function addEventListener(type, fn) {
    bus.addEventListener(type, fn);
  }

  function removeEventListener(type, fn) {
    bus.removeEventListener(type, fn);
  }

  function getDuckFactor() {
    return channel.music.duck?.gain?.value ?? 1;
  }

  function getCreditsLine() {
    return "Music & SFX: PUNK ME (procedural, CC0). Voice lines: cast recordings (pending).";
  }

  loadStorage();
  if (typeof window !== "undefined" && window.speechSynthesis) {
    window.speechSynthesis.getVoices();
  }

  return {
    unlockAudio,
    isUnlocked,
    setLocationMusic,
    startIntroAudio,
    stopIntroAudio,
    playSfx,
    playProceduralTone,
    playLine,
    stopSpeech,
    setMuted,
    getMuted,
    setChannelVolume,
    getChannelVolume,
    setTemporaryVoice,
    getTemporaryVoice,
    exportSettings,
    importFromPlayerSave,
    getVoiceAvailability,
    refreshVoiceAvailability,
    addEventListener,
    removeEventListener,
    getDuckFactor,
    getCreditsLine,
    /** @internal tests */
    _test: { getCtx: () => ctx, isDucking: () => ducking }
  };
}

export function initAudioManager() {
  if (!instance) instance = createAudioManager();
  window.AudioManager = instance;
  return instance;
}

export function getAudioManager() {
  return instance || initAudioManager();
}
