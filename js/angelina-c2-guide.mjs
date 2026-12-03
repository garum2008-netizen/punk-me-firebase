/**
 * Event-driven Angelina C-v2 guide: dedup per run, RU/EN switch, skip.
 */
const COOLDOWN_MS = 45000;
const EVENT_TO_LINE = {
  boot: "c2_welcome_play",
  "loc:room": "c2_house13_room",
  "loc:kitchen": "c2_kitchen",
  "loc:street": "c2_street_razor",
  "loc:cemetery": "c2_cemetery_night",
  talk_razor: "c2_street_razor",
  discovery: "c2_discovery_hint",
  next_step: "c2_next_step"
};

let linesCache = null;
let spokenEvents = new Set();
let lastFireAt = {};
let currentLineId = "";
let pendingLangReplay = false;

function lang() {
  return typeof window.getLanguage === "function" ? window.getLanguage() : "ru";
}

function langCode() {
  const l = lang();
  return l === "en" ? "en" : "ru";
}

async function loadLines() {
  if (linesCache) return linesCache;
  const res = await fetch("data/angelina-c2-lines.json");
  linesCache = await res.json();
  return linesCache;
}

function shouldSkipCleanCapture() {
  return typeof window.__punkIsCleanCapture === "function" && window.__punkIsCleanCapture();
}

function canPlayEvent(eventKey) {
  if (spokenEvents.has(eventKey)) return false;
  const last = lastFireAt[eventKey] || 0;
  if (Date.now() - last < COOLDOWN_MS) return false;
  return true;
}

function markEvent(eventKey) {
  spokenEvents.add(eventKey);
  lastFireAt[eventKey] = Date.now();
}

async function speakLine(lineId, opts = {}) {
  if (shouldSkipCleanCapture() && !opts.force) return;
  const lines = await loadLines();
  const entry = lines[lineId];
  if (!entry) return;
  const code = langCode();
  const subtitle = entry[code] || entry.ru || entry.en || "";
  const emotion = entry.emotion || "neutral";
  currentLineId = lineId;
  window.AngelinaC2Host?.setEmotion?.(emotion);
  window.AngelinaC2Host?.setSubtitle?.(subtitle);
  window.AngelinaC2Host?.ensureVisible?.();
  const legacy = document.getElementById("angelinaGuide");
  if (legacy) legacy.hidden = true;
  const voiceSub = document.getElementById("voiceSubtitle");
  if (voiceSub) {
    voiceSub.textContent = "";
    voiceSub.classList.remove("visible");
  }
  const am = window.AudioManager;
  if (!am?.playLine) return;
  await am.unlockAudio?.();
  am.playLine(lineId, {
    characterId: "angelina",
    lang: code,
    subtitle
  });
}

function tryEvent(eventKey, lineId) {
  if (!canPlayEvent(eventKey)) return;
  markEvent(eventKey);
  speakLine(lineId || EVENT_TO_LINE[eventKey]);
}

function ensureCompanionVisible() {
  window.AngelinaC2Host?.ensureVisible?.();
}

function skipCurrent() {
  window.AudioManager?.stopSpeech?.();
  window.AngelinaC2Host?.setSubtitle?.("");
  currentLineId = "";
  ensureCompanionVisible();
  window.AngelinaC2Host?.setEmotion?.("neutral");
  lipReset();
}

function lipReset() {
  window.AudioManager?.addEventListener?.("onLineEnd", () => {});
}

function onLanguageChanged() {
  if (!currentLineId) return;
  window.AudioManager?.stopSpeech?.();
  pendingLangReplay = true;
  speakLine(currentLineId, { force: true }).finally(() => {
    pendingLangReplay = false;
  });
}

function onLocation(loc) {
  if (!loc) return;
  ensureCompanionVisible();
  const key = `loc:${loc}`;
  const lineId = EVENT_TO_LINE[key];
  if (lineId) tryEvent(key, lineId);
}

function onBoot() {
  ensureCompanionVisible();
  setTimeout(() => tryEvent("boot", "c2_welcome_play"), 600);
}

function onTalkRazor() {
  tryEvent("talk_razor", "c2_street_razor");
}

function onDiscovery() {
  tryEvent("discovery", "c2_discovery_hint");
}

function wireSkip() {
  const btn = document.getElementById("angelinaC2Skip");
  btn?.addEventListener("click", e => {
    e.stopPropagation();
    skipCurrent();
  });
  document.addEventListener("keydown", e => {
    if (e.key === "Escape" || (e.key === "s" && !e.ctrlKey && !e.metaKey && !e.altKey)) {
      const host = document.getElementById("angelinaC2Host");
      if (host && !host.hidden) {
        e.preventDefault();
        skipCurrent();
      }
    }
  });
}

function wireAudioSubtitles() {
  const am = window.AudioManager;
  if (!am?.addEventListener) return;
  am.addEventListener("onLineStart", e => {
    const sub = e.detail?.subtitle;
    if (sub) window.AngelinaC2Host?.setSubtitle?.(sub);
  });
  am.addEventListener("onLineEnd", () => {
    if (!pendingLangReplay) window.AngelinaC2Host?.setSubtitle?.("");
  });
}

function hookStoryEvents() {
  const se = window.StoryEngine;
  if (!se || se.__c2Hooked) return;
  const orig = se.fireStoryEvent?.bind(se);
  if (!orig) return;
  se.__c2Hooked = true;
  se.fireStoryEvent = name => {
    const out = orig(name);
    if (["decor_placed", "quest_complete", "job_cemetery_done"].includes(name)) {
      window.AngelinaC2Guide?.onDiscovery?.();
    }
    return out;
  };
}

export function initAngelinaC2Guide() {
  if (typeof window === "undefined") return;
  wireSkip();
  wireAudioSubtitles();
  hookStoryEvents();
  window.addEventListener("load", hookStoryEvents);
  setTimeout(hookStoryEvents, 500);
  if (window.__punkC2BootPending) {
    window.__punkC2BootPending = false;
    onBoot();
  }
  const prevLang = window.onLanguageChanged;
  window.onLanguageChanged = () => {
    prevLang?.();
    onLanguageChanged();
  };
  if (window.__playerLoaded) ensureCompanionVisible();
  window.addEventListener("punk-player-ready", ensureCompanionVisible);

  window.AngelinaC2Guide = {
    ensureVisible: ensureCompanionVisible,
    onBoot,
    onLocation,
    onTalkRazor,
    onDiscovery,
    skip: skipCurrent,
    speakLine,
    get currentLineId() {
      return currentLineId;
    },
    resetSession() {
      spokenEvents = new Set();
      lastFireAt = {};
    }
  };
}