/** First-session onboarding chain (RU/EN/DA via i18n). */
const ONBOARDING_STEPS = [
  { id: "move", key: "moved", goal: 1, reward: { coins: 20, xp: 15 },
    target: () => ({ loc: "room", wx: -4.2, wz: 3.8 }) },
  { id: "go_street", key: "visit_street", goal: 1, reward: { coins: 30, xp: 20 },
    target: () => ({ loc: "room", wx: 0, wz: 5.2 }) },
  { id: "talk_razor", key: "talk_razor", goal: 1, reward: { coins: 40, xp: 25 },
    target: () => ({ loc: "street", npcId: "razor" }) },
  { id: "visit_cemetery", key: "visit_cemetery", goal: 1, reward: { coins: 50, xp: 30 },
    target: () => ({ loc: "street", wx: 10, wz: -2 }) },
  { id: "win_fight", key: "win_fight", goal: 1, reward: { coins: 80, xp: 45 },
    target: () => ({ loc: "cemetery", wx: 0.2, wz: 1.6 }) },
  { id: "shop_buy", key: "shop_buy", goal: 1, reward: { coins: 25, xp: 35 },
    target: () => ({ loc: "room", wx: -1, wz: 0, ui: "shop" }) },
  { id: "room_decor", key: "room_decor", goal: 1, reward: { coins: 20, xp: 20 },
    target: () => ({ loc: "room", wx: 2.35, wz: -1.6, ui: "decor" }) },
  { id: "city_build", key: "city_build", goal: 1, reward: { coins: 55, xp: 40 },
    target: () => ({ loc: "city", wx: 0.2, wz: 3.1, ui: "build" }) }
];

/** Portal waypoints when the player is not yet in the step's target location. */
const PORTAL_WAYPOINTS = {
  street: { room: { wx: 0, wz: 5.2 } },
  cemetery: { street: { wx: 10, wz: -2 }, room: { wx: 0, wz: 5.2 } },
  city: { street: { wx: 0, wz: 8 }, room: { wx: 0, wz: 5.2 } }
};

function ensureOnboardingShape(ob) {
  const src = ob && typeof ob === "object" ? ob : {};
  const step = Number.isFinite(src.step) ? src.step : 0;
  return {
    step,
    progress: src.progress && typeof src.progress === "object" && !Array.isArray(src.progress) ? src.progress : {},
    done: !!src.done,
    paid: src.paid && typeof src.paid === "object" && !Array.isArray(src.paid) ? src.paid : {}
  };
}

/**
 * Restore onboarding from RTDB. Saves that never stored `onboarding`
 * must not pay the move reward again.
 */
function normalizeFromSave(player, saved) {
  if (saved && typeof saved === "object") return ensureOnboardingShape(saved);
  const ob = ensureOnboardingShape(null);
  const location = player?.location;
  const progressed =
    (player?.xp || 0) > 0 ||
    (player?.coins || 0) > 100 ||
    (!!location && location !== "room");
  if (progressed) {
    ob.paid.move = true;
    if ((player?.xp || 0) >= 15 || (!!location && location !== "room")) ob.step = 1;
  }
  const joined =
    player?.gang_rank === "gang_member" ||
    player?.story?.flags?.joined_gang ||
    player?.story?.gang_rank === "gang_member";
  if (joined) {
    ob.done = true;
    ob.step = ONBOARDING_STEPS.length;
  }
  return ob;
}

function ensurePlayerOnboarding() {
  if (!window.me) return null;
  window.me.onboarding = ensureOnboardingShape(window.me.onboarding);
  return window.me.onboarding;
}

function stepIndex() {
  if (!window.me?.onboarding) return -1;
  if (window.me.onboarding.done) return -1;
  return Math.min(window.me.onboarding.step ?? 0, ONBOARDING_STEPS.length - 1);
}

function currentStep() {
  const i = stepIndex();
  return i < 0 ? null : ONBOARDING_STEPS[i];
}

function progress() {
  return window.me?.onboarding?.progress || {};
}

function bump(key, amt = 1) {
  const st = currentStep();
  if (!st || st.key !== key) return;
  const ob = ensurePlayerOnboarding();
  if (!ob) return;
  ob.progress[key] = (ob.progress[key] || 0) + amt;
  if (ob.progress[key] >= st.goal) completeStep();
  else saveMeQuiet();
  renderOnboardingQuest();
}

function completeStep() {
  const st = currentStep();
  if (!st) return;
  const ob = ensurePlayerOnboarding();
  if (!ob) return;
  const r = st.reward || {};
  const alreadyPaid = !!ob.paid[st.id];
  if (!alreadyPaid) {
    if (!window.isOwner && r.coins) window.me.coins += r.coins;
    if (r.xp) window.me.xp += r.xp;
    ob.paid[st.id] = true;
  }
  const shown = alreadyPaid ? 0 : (r.coins || 0);
  toast((typeof t === "function" ? t("onboard_step_done") : "Step complete!") + " +" + shown);
  window.me.onboarding.step = (window.me.onboarding.step || 0) + 1;
  window.me.onboarding.progress = {};
  const next = currentStep();
  if (st.id === "talk_razor") window.Chapter1?.showScene?.("conflict");
  if (st.id === "visit_cemetery" || st.id === "win_fight") window.Chapter1?.showScene?.("climax");
  if (st.id === "go_street" || st.id === "visit_cemetery" || st.id === "city_build") {
    if (window.MissingSignal?.reconcileTrainingPortals?.()) window.saveMe?.();
  }
  if (window.me.onboarding.step >= ONBOARDING_STEPS.length) {
    window.me.onboarding.done = true;
    toast(typeof t === "function" ? t("onboard_all_done") : "Onboarding complete!");
    window.MissingSignal?.reconcileTrainingPortals?.();
    window.StoryEngine?.onOnboardingComplete?.();
  }
  if (window.saveMe) saveMe();
  else saveMeQuiet();
  renderOnboardingQuest();
  syncGuideTarget();
  window.Chapter1?.tryFinishChapter?.();
  window.Chapter1?.refreshGuide?.();
}

function saveMeQuiet() {
  if (window.saveMe) saveMe();
}

function renderOnboardingQuest() {
  const box = document.getElementById("questBox");
  if (!box) return;
  if (window.me?.onboarding?.done) {
    if (typeof renderQuest === "function") renderQuest();
    return;
  }
  const st = currentStep();
  if (!st) return;
  const i = stepIndex() + 1;
  const title = typeof t === "function" ? t("onboard_title") : "Your mission";
  const stepTitle = typeof t === "function" ? t(`onboard_${st.id}_title`) : st.id;
  const stepText = typeof t === "function" ? t(`onboard_${st.id}_text`) : "";
  const prog = progress()[st.key] || 0;
  box.innerHTML = `<div class="quest-tracker">
    <b>${escapeHtml(title)}</b> <span class="quest-step-num">${i}/${ONBOARDING_STEPS.length}</span>
    <div class="quest-step-title">${escapeHtml(stepTitle)}</div>
    <div class="quest-step-text">${escapeHtml(stepText)}</div>
    <div class="quest-progress">${prog}/${st.goal}</div>
  </div>`;
}

function waypointToReach(destLoc) {
  const here = window.me?.location;
  if (!here || here === destLoc) return null;
  const map = PORTAL_WAYPOINTS[destLoc];
  return map?.[here] || null;
}

function awaitingRazorDuel() {
  const p = window.me;
  return !!(p?.onboarding?.done && !p.chapter1?.ended && !p.story?.flags?.joined_gang);
}

function getGuideTarget() {
  const p = window.me;
  if (awaitingRazorDuel()) {
    if (p.location !== "street") return waypointToReach("street");
    return { npcId: "razor" };
  }
  const st = currentStep();
  if (!st || !p) return null;
  const tgt = st.target();
  if (tgt.ui === "shop" || tgt.ui === "build") {
    if (window.me.location === tgt.loc) return { wx: tgt.wx, wz: tgt.wz };
    return waypointToReach(tgt.loc) || null;
  }
  if (tgt.loc && window.me.location !== tgt.loc) {
    const wp = waypointToReach(tgt.loc);
    if (wp) return { wx: wp.wx, wz: wp.wz };
    return null;
  }
  if (tgt.npcId) return { npcId: tgt.npcId };
  if (tgt.wx != null && tgt.wz != null) return { wx: tgt.wx, wz: tgt.wz };
  return null;
}

function syncGuideTarget() {
  if (!window.World3D?.setGuideTarget) return;
  World3D.setGuideTarget(getGuideTarget());
}

function onMove(x, y) {
  const st = currentStep();
  if (!st || st.key !== "moved") return;
  if (!window.me._onboardOrigin) window.me._onboardOrigin = { x, y };
  const o = window.me._onboardOrigin;
  if (Math.hypot(x - o.x, y - o.y) > 8) bump("moved", 1);
}

function onEnterLocation(loc) {
  const st = currentStep();
  if (st?.key === "visit_street" && loc === "street") bump("visit_street", 1);
  if (st?.key === "visit_cemetery" && loc === "cemetery") bump("visit_cemetery", 1);
  syncGuideTarget();
  window.Chapter1?.refreshGuide?.();
}

function onTalkRazor() { bump("talk_razor", 1); }
function onVisitCemetery() { if (window.me?.location === "cemetery") bump("visit_cemetery", 1); }
function onWinFight() { bump("win_fight", 1); }
function onShopBuy() { bump("shop_buy", 1); }
function onRoomDecor() { bump("room_decor", 1); }
function onCityBuild() { bump("city_build", 1); }
function stepId() {
  return currentStep()?.id || "";
}

function adaptSpawnLocation() {
  if (!window.me?.onboarding || window.me.onboarding.done) return;
  const loc = window.me.location;
  if (!loc || loc === "room") return;
  const st = currentStep();
  if (st?.key === "moved") {
    window.me.onboarding.progress.moved = st.goal;
    completeStep();
  }
}

function initOnboarding() {
  if (!window.me) return;
  ensurePlayerOnboarding();
  renderOnboardingQuest();
  syncGuideTarget();
  window.Chapter1?.refreshGuide?.();
}

window.Onboarding = {
  init: initOnboarding,
  adaptSpawnLocation,
  render: renderOnboardingQuest,
  syncGuideTarget,
  onMove,
  onEnterLocation,
  onTalkRazor,
  onVisitCemetery,
  onWinFight,
  onShopBuy,
  onRoomDecor,
  onCityBuild,
  stepId,
  getGuideTarget,
  normalizeFromSave,
  isActive: () => !!(window.me?.onboarding && !window.me.onboarding.done)
};
