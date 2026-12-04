/* Localized story recordings and browser speech for dialogue outside the recordings. */
const Voice = (() => {
  let manifest;
  let listening = false;
  let serial = 0;
  let pendingGroup;
  let boundManager;
  let activeActor;
  const profiles = {
    angelina: [1.12, 0.96], razor: [0.8, 0.93], spark: [1.2, 1.04],
    cctv: [0.9, 0.97], radio: [0.82, 1.01], foreman: [0.86, 1.02],
    gravedigger: [0.74, 0.94], mohawk: [0.91, 1.08], plukh: [1.25, 1.04],
    tony: [0.96, 1.1], zoya: [1.03, 0.92], agata: [1.14, 1.02],
    cobalt: [1.06, 1.09], mom: [1.1, 0.93], bolt: [0.85, 1.12]
  };

  function bindManager(manager) {
    if (boundManager === manager) return;
    boundManager = manager;
    manager.addEventListener("onLineStart", event => {
      if (!event.detail?.group) return;
      listening = true;
      activeActor = event.detail.characterId;
      window.World3D?.setTalking?.(activeActor, true);
    });
    manager.addEventListener("onLineEnd", event => {
      if (!event.detail?.group) return;
      listening = false;
      window.World3D?.setTalking?.(activeActor, false);
      activeActor = null;
    });
  }

  function loadManifest() {
    if (!manifest) {
      manifest = fetch("data/story/voice-cast.json").then(res => res.ok ? res.json() : null).catch(() => null);
    }
    return manifest;
  }

  function stop(group = "dialogue") {
    if (pendingGroup === group) serial++;
    window.AudioManager?.stopSpeech?.(group);
  }

  async function readDialogue(characterId, text, { group = "dialogue", replay = false } = {}) {
    const manager = window.AudioManager;
    if (!text || !manager || manager.getMuted() || window.__punkIsCleanCapture?.()) return;
    if (document.body.classList.contains("ms-cold-open")) return;
    const actor = (characterId || "npc").replace(/^npc_/, "").replace(/^angelina_.*$/, "angelina");
    if (actor === "angelina" && window.AngelinaC2Guide?.isTextOnly?.()) return;
    const lang = window.getLanguage?.() || "en";
    const key = actor + ":" + ([...text].reduce((hash, c) => (Math.imul(hash, 31) + c.charCodeAt(0)) >>> 0, 0)).toString(16);
    const stamp = ++serial;
    pendingGroup = group;
    bindManager(manager);
    // Start the unlock directly from button gestures; don't interrupt other speech while loading a recording.
    const [ready, cast] = await Promise.all([manager.unlockAudio(), loadManifest()]);
    if (!ready || serial !== stamp || manager.getMuted()) return;
    if (group === "narration" && !replay && document.querySelector("#storyDialog.active")) return;
    const clip = cast?.[lang]?.[key];
    const [pitch, rate] = profiles[actor] || [1, 1];
    manager.stopSpeech();
    manager.playLine(key, {
      characterId: actor, group, lang, subtitle: text, pitch, rate,
      url: clip ? `assets/audio/voice/story-cast/${lang}-${String(clip[0]).padStart(2, "0")}.mp3` : null,
      segment: clip?.slice(1),
      allowSynthetic: true
    });
  }

  function speakCharacter(id, text) {
    const dialog = document.querySelector("#gangModal.active #dialogArea");
    if (dialog?.querySelector(".dialog-box") && !dialog.querySelector(".story-listen")) {
      const listen = document.createElement("button");
      listen.type = "button";
      listen.className = "btn secondary story-listen";
      listen.textContent = window.t?.("dialog_listen") || "🔊 Listen";
      listen.onclick = () => readDialogue(id, text, { replay: true });
      dialog.prepend(listen);
    }
    void readDialogue(id, text);
  }

  function speak(text) {
    const el = document.getElementById("voiceSubtitle");
    if (!el || !text) return;
    el.textContent = text;
    el.classList.add("visible");
    clearTimeout(el._hideT);
    el._hideT = setTimeout(() => el.classList.remove("visible"), Math.max(2200, text.length * 45));
  }

  return {
    speak,
    speakCharacter,
    readDialogue,
    stop,
    isSpeaking: () => listening,
    setMuted: muted => window.AudioManager?.setMuted?.(muted),
    getMuted: () => window.AudioManager?.getMuted?.() ?? false,
    setVolume: level => window.AudioManager?.setChannelVolume?.("speech", level),
    getVolume: () => window.AudioManager?.getChannelVolume?.("speech") ?? 1
  };
})();

window.Voice = Voice;
