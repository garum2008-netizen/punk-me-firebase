const SCENE_LINES = {
  room: "c2_house13_room",
  kitchen: "c2_kitchen_cook",
  street: "c2_street_razor",
  cemetery: "c2_cemetery_night"
};
const MUTE_KEY = "punkme_angelina_text_only";
const SPOKEN = new Set();
let linesRequest;
let currentLineId = "";
let requestId = 0;
let textOnly = false;
try { textOnly = localStorage.getItem(MUTE_KEY) === "1"; } catch {}

function lang() {
  return window.getLanguage?.() || "ru";
}

function loadLines() {
  if (!linesRequest) {
    linesRequest = fetch("data/angelina-c2-lines.json").then(res => {
      if (!res.ok) throw new Error("Angelina lines unavailable");
      return res.json();
    }).catch(err => {
      linesRequest = null;
      throw err;
    });
  }
  return linesRequest;
}

function refreshControls() {
  const button = document.getElementById("angelinaC2Mute");
  if (button) {
    button.textContent = textOnly
      ? ({ ru: "Включить голос", en: "Enable voice", da: "Slå stemme til" }[lang()])
      : ({ ru: "Только текст", en: "Text only", da: "Kun tekst" }[lang()]);
    button.setAttribute("aria-pressed", String(textOnly));
  }
  const replay = document.getElementById("angelinaC2Replay");
  if (replay) {
    replay.textContent = window.t?.("dialog_listen") || "🔊 Listen";
    replay.disabled = textOnly || !currentLineId;
  }
}

function setGoal(text) {
  const goal = document.getElementById("angelinaC2Goal");
  if (goal) goal.textContent = text || "";
}

async function speakLine(lineId, { replay = false } = {}) {
  if (!lineId || window.__punkIsCleanCapture?.()) return;
  const id = ++requestId;
  const am = window.AudioManager;
  // Start the unlock directly from the click so Safari grants audio playback.
  const unlocked = replay && !textOnly ? am?.unlockAudio?.() : null;
  let entry;
  try { entry = (await loadLines())[lineId]; } catch { return; }
  if (!entry || id !== requestId) return;
  const code = lang();
  currentLineId = lineId;
  const subtitle = entry[code];
  window.AngelinaC2Host?.ensureVisible?.();
  window.AngelinaC2Host?.setEmotion?.(entry.emotion || "neutral");
  window.AngelinaC2Host?.setSubtitle?.(subtitle);
  refreshControls();
  if (!replay && window.MissingSignal?.hasNarration?.()) return;
  if (textOnly || am?.getMuted?.() || !am?.playLine || document.body.classList.contains("ms-cold-open")) return;
  if (!(await (unlocked || am.unlockAudio?.())) || id !== requestId) return;
  am.stopSpeech();
  am.playLine(lineId, { characterId: "angelina", lang: code, subtitle });
}

function guideOnce(key, lineId) {
  if (!lineId || SPOKEN.has(key)) return;
  SPOKEN.add(key);
  void speakLine(lineId);
}

function onLocation(loc) {
  if (!loc) return;
  window.AngelinaC2Host?.ensureVisible?.();
  window.Chapter1?.refreshGuide?.();
  guideOnce(loc, SCENE_LINES[loc]);
}

function onBoot() {
  window.AngelinaC2Host?.ensureVisible?.();
  window.Chapter1?.refreshGuide?.();
  if (!currentLineId) guideOnce("boot", "c2_welcome_play");
}

function onDiscovery() {
  guideOnce("discovery", "c2_discovery_hint");
}

function hookStoryEvents() {
  const se = window.StoryEngine;
  if (!se?.fireStoryEvent || se.__c2Hooked) return;
  const fire = se.fireStoryEvent.bind(se);
  se.__c2Hooked = true;
  se.fireStoryEvent = name => {
    const result = fire(name);
    if (["decor_placed", "quest_complete", "job_cemetery_done"].includes(name)) onDiscovery();
    return result;
  };
}

function skipCurrentLine() {
  requestId++;
  window.AudioManager?.stopSpeech?.();
  window.AngelinaC2Host?.setSubtitle?.("");
  window.AngelinaC2Host?.setEmotion?.("neutral");
  window.AngelinaC2Host?.ensureVisible?.();
}

function addGuideControls() {
  const card = document.querySelector(".angelina-c2-card");
  if (!card || document.getElementById("angelinaC2Goal")) return;
  const goal = document.createElement("p");
  goal.id = "angelinaC2Goal";
  goal.className = "angelina-c2-goal";
  const controls = document.createElement("div");
  controls.className = "angelina-c2-controls";
  for (const spec of [
    { id: "angelinaC2Replay", cls: "btn secondary" },
    { id: "angelinaC2Mute", cls: "btn secondary" },
    { id: "angelinaC2Skip", cls: "btn secondary angelina-c2-skip", labelKey: "crawl_skip" }
  ]) {
    const button = document.createElement("button");
    button.type = "button";
    button.id = spec.id;
    button.className = spec.cls;
    if (spec.labelKey) button.textContent = window.t?.(spec.labelKey) || "Skip";
    controls.append(button);
  }
  const skipLegacy = document.getElementById("angelinaC2Skip");
  if (skipLegacy && skipLegacy.parentElement === card) {
    card.insertBefore(goal, skipLegacy);
    skipLegacy.replaceWith(controls);
  } else {
    card.append(goal, controls);
  }
}

export function initAngelinaC2Guide() {
  addGuideControls();
  const replay = () => speakLine(currentLineId, { replay: true });
  document.getElementById("angelinaC2Replay")?.addEventListener("click", replay);
  document.getElementById("angelinaC2Skip")?.addEventListener("click", () => skipCurrentLine());
  document.getElementById("angelinaC2Mute")?.addEventListener("click", () => {
    textOnly = !textOnly;
    try { localStorage.setItem(MUTE_KEY, textOnly ? "1" : "0"); } catch {}
    refreshControls();
    if (textOnly) {
      requestId++;
      window.AudioManager?.stopSpeech?.();
    } else {
      void replay();
    }
  });
  const prevLang = window.onLanguageChanged;
  window.onLanguageChanged = () => {
    prevLang?.();
    window.World3D?.refreshRoomBuildToolbar?.();
    refreshControls();
    if (currentLineId) void speakLine(currentLineId, { replay: true });
  };

  window.AngelinaC2Guide = {
    ensureVisible: () => window.AngelinaC2Host?.ensureVisible?.(),
    onBoot,
    onLocation,
    onTalkRazor: () => window.Chapter1?.refreshGuide?.(),
    onDiscovery,
    setGoal,
    isTextOnly: () => textOnly,
    skip: skipCurrentLine,
    speakLine,
    get currentLineId() { return currentLineId; },
    resetSession: () => {
      SPOKEN.clear();
      currentLineId = "";
      requestId++;
    }
  };
  refreshControls();
  hookStoryEvents();
  window.addEventListener("load", hookStoryEvents);
  if (window.__punkC2BootPending || window.__playerLoaded) {
    window.__punkC2BootPending = false;
    onBoot();
  }
  window.addEventListener("punk-player-ready", onBoot);
}
