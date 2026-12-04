import * as THREE from "three";
import { buildFurnitureMesh, FURNITURE_CATALOG } from "./room-furniture-catalog.mjs";

const DECOR_KEY = "punkme_room_decor_v21";
let ctxGet = null;
let state = {
  cemetery: null,
  duel: null,
  fetch: null,
  decor: { mode: false, ghost: null, group: null, pick: "sofa", tool: "place", status: "", rot: 0, selected: null, keyHandler: null },
  jukeboxTrack: 0
};

function box(w, h, d, color, emi = 0) {
  const m = new THREE.Mesh(
    new THREE.BoxGeometry(w, h, d),
    new THREE.MeshStandardMaterial({ color, emissive: emi || color, emissiveIntensity: emi ? 0.7 : 0, roughness: 0.7 })
  );
  return m;
}

function hudEl() {
  return document.getElementById("gameplayHud");
}

function setHud(html) {
  const el = hudEl();
  if (el) el.innerHTML = html;
}

function loadDecor() {
  try { return JSON.parse(localStorage.getItem(DECOR_KEY) || "[]"); } catch { return []; }
}

function saveDecor(items) {
  localStorage.setItem(DECOR_KEY, JSON.stringify(items));
}

export function bindGameplayToWorld3D(api, getCtx) {
  ctxGet = getCtx;
  api.startCemeteryJobMini = () => startCemeteryJob();
  api.startDuel3D = (nid, opts) => startDuel3D(nid || "razor", opts);
  api.prepareDuelCapturePose = (nid) => prepareDuelCapturePose(nid || "razor");
  api.setDecorGhostScreenCenter = () => setDecorGhostScreenCenter();
  api.stopDuel3D = () => stopDuel3D(false);
  api.throwFetchBall = () => throwFetchBall();
  api.setDecorMode = on => setDecorMode(!!on);
  api.placeDecorAt = (wx, wz, type) => placeDecorAt(wx, wz, type);
  api.refreshRoomBuildToolbar = paintDecorToolbar;
  api.getDecorPick = () => state.decor.pick;
  api.setDecorPick = id => setDecorPick(id);
  api.setDecorGhostAt = (wx, wz) => setDecorGhostAt(wx, wz);
  api.updateDecorGhostFromEvent = e => updateDecorGhostFromEvent(e);
  api.endAllGameplayActivities = endAllGameplayActivities;
  api.isDuelActive = () => isDuelActive();
  api.getDuelDebug = () =>
    state.duel
      ? { active: state.duel.active, plHits: state.duel.plHits, npcHits: state.duel.npcHits, nid: state.duel.nid }
      : null;
  api.measureDuelFraming = () => measureDuelFraming();
  api.frameDuelCamera = () => {
    const ctx = ctxGet?.();
    const d = state.duel;
    if (!ctx || !d) return false;
    const pl = ctx.actors.get("player");
    const npc = ctx.actors.get("npc_" + d.nid) || ctx.actors.get("npc_razor");
    if (!pl || !npc) return false;
    frameDuelCamera(ctx, pl, npc);
    return true;
  };
  api.armDuelCaptureSpam = () => {
    if (!state.duel) return false;
    state.duel.cd = 0;
    state.duel.npcCd = 999;
    state.duel.firstTo = 99;
    return true;
  };
  api.isGameplayActivityActive = isGameplayActivityActive;
  api.decorPointerDown = decorPointerDown;
  api.handleDecorKey = key => handleDecorKey(key);
  api.cycleJukebox = () => cycleJukebox();
  api.snapHeroForShop = bare => snapHeroCosmetics(!!bare);
}

export function endAllGameplayActivities() {
  if (state.cemetery?.active) endCemeteryJob(false);
  if (state.duel?.active) stopDuel3D(false);
  state.fetch = null;
  setHud("");
  document.getElementById("duel3dHud")?.classList.add("hidden");
  document.getElementById("duel3dResult")?.classList.add("hidden");
  document.getElementById("fightOverlay")?.classList.remove("active");
  if (state.decor.mode) setDecorMode(false);
  if (window.me) window.me._decorMode = false;
}

export function onGameplayLocationChanged(nextLocId, prevLocId) {
  if (!prevLocId || prevLocId === nextLocId) return;
  endAllGameplayActivities();
}

export function isGameplayActivityActive() {
  return !!(state.cemetery?.active || state.duel?.active || state.fetch?.active || state.decor.mode);
}

export function isDuelActive() {
  return !!state.duel?.active;
}

export function onGameplayLocationBuilt(locId, root, bounds) {
  state.decor.group = null;
  if (locId !== "room" || !root) return;
  const g = new THREE.Group();
  g.name = "roomDecorPlaced";
  root.add(g);
  state.decor.group = g;
  loadDecor().forEach((item, i) => spawnDecorMesh(g, item, i));
}

function spawnDecorMesh(parent, item, idx) {
  const g = buildFurnitureMesh(item.type || "sofa");
  g.position.set(item.x, item.y || 0, item.z);
  g.rotation.y = item.rot || 0;
  g.userData.decorIndex = idx;
  g.userData.decorType = item.type;
  parent.add(g);
  return g;
}

function refreshDecorMeshes() {
  const g = state.decor.group;
  if (!g) return;
  while (g.children.length) g.children[0].removeFromParent();
  loadDecor().forEach((item, i) => spawnDecorMesh(g, item, i));
}

function setDecorHighlight(mesh, on) {
  if (!mesh) return;
  mesh.traverse(o => {
    if (!o.isMesh || !o.material) return;
    const mats = Array.isArray(o.material) ? o.material : [o.material];
    mats.forEach(m => {
      if (!m.emissive) return;
      if (on) {
        m.emissive.set(0x00ffcc);
        m.emissiveIntensity = 0.45;
      } else {
        m.emissiveIntensity = m.userData._baseEmi ?? 0;
      }
    });
  });
}

export function tickGameplayV21(dt, ctx) {
  if (state.cemetery?.active) tickCemetery(dt, ctx);
  if (state.duel?.active) tickDuel(dt, ctx);
  if (state.fetch?.active) tickFetch(dt, ctx);
  updateDuelHpBars(ctx);
}

function startCemeteryJob() {
  const ctx = ctxGet?.();
  if (!ctx?.locationRoot || ctx.currentLoc !== "cemetery") return false;
  const root = new THREE.Group();
  root.name = "cemeteryJob";
  ctx.locationRoot.add(root);
  const candles = [];
  for (let i = 0; i < 6; i++) {
    const c = box(0.08, 0.25, 0.08, 0x442211);
    const flame = box(0.06, 0.08, 0.06, 0xffaa22, 0xff6600);
    flame.position.y = 0.2;
    flame.material.emissiveIntensity = 0.15;
    const g = new THREE.Group();
    g.add(c, flame);
    g.position.set(-2.5 + i * 1, 0, -1 + (i % 2) * 2.5);
    root.add(g);
    candles.push({ g, flame, lit: false });
  }
  const ghosts = [];
  for (let i = 0; i < 3; i++) {
    const ghost = box(0.35, 0.5, 0.2, 0xaaddff, 0x88ccff);
    ghost.position.set(-3 + i * 3, 0.8, 3.5);
    ghost.material.transparent = true;
    ghost.material.opacity = 0.75;
    ghost.userData.ghostId = i;
    root.add(ghost);
    ghosts.push({ mesh: ghost, caught: false, t: i });
  }
  state.cemetery = {
    active: true,
    root,
    candles,
    ghosts,
    end: performance.now() + 28000,
    lit: 0,
    caught: 0,
    nextLight: performance.now() + 1200
  };
  setHud(`<b>${t("job_cemetery_hud")}</b><div class="gp-bar"><span id="gpCemeteryBar" style="width:0%"></span></div><div id="gpCemeteryTimer">28s</div>`);
  return true;
}

function tickCemetery(dt, ctx) {
  const job = state.cemetery;
  if (!job) return;
  const now = performance.now();
  const left = Math.max(0, Math.ceil((job.end - now) / 1000));
  const timer = document.getElementById("gpCemeteryTimer");
  if (timer) timer.textContent = `${left}s · ${t("job_candles")} ${job.lit}/6 · ${t("job_ghosts")} ${job.caught}/3`;
  if (now >= job.nextLight && job.lit < job.candles.length) {
    const c = job.candles[job.lit];
    c.lit = true;
    c.flame.material.emissiveIntensity = 1.4;
    job.lit++;
    job.nextLight = now + 900;
  }
  const pl = ctx.actors?.get("player");
  job.ghosts.forEach(g => {
    if (g.caught) return;
    g.t += dt;
    g.mesh.position.y = 0.75 + Math.sin(g.t * 3) * 0.25;
    g.mesh.position.x += Math.sin(g.t * 1.2) * dt * 0.15;
    if (pl) {
      const d = Math.hypot(pl.wx - g.mesh.position.x, pl.wz - g.mesh.position.z);
      if (d < 1.65) {
        g.caught = true;
        g.mesh.visible = false;
        job.caught++;
      }
    }
  });
  if (pl && window._lastInteract && consumeInteractNearGhosts(pl, job)) {
    job.caught++;
  }
  const prog = ((job.lit / 6) + (job.caught / 3)) / 2;
  const bar = document.getElementById("gpCemeteryBar");
  if (bar) bar.style.width = `${prog * 100}%`;
  if (now >= job.end || (job.lit >= 6 && job.caught >= 3)) endCemeteryJob(job.lit >= 6);
}

function consumeInteractNearGhosts(pl, job) {
  if (!window._lastInteract) return false;
  let hit = false;
  job.ghosts.forEach(g => {
    if (g.caught) return;
    const d = Math.hypot(pl.wx - g.mesh.position.x, pl.wz - g.mesh.position.z);
    if (d < 1.8) { g.caught = true; g.mesh.visible = false; hit = true; }
  });
  window._lastInteract = false;
  return hit;
}

function endCemeteryJob(success) {
  const job = state.cemetery;
  if (!job) return;
  job.root.removeFromParent();
  state.cemetery = null;
  setHud("");
  window._cemeteryJobDone?.(success);
}

const duelHidden = [];

function hideDuelOccluders(ctx) {
  if (ctx.car?.group) ctx.car.group.visible = false;
  ctx.locationRoot?.traverse?.(o => {
    if (!o.visible) return;
    const tag = String(o.userData?.propTag || o.parent?.userData?.propTag || "");
    const blocks = tag === "street_car" || tag === "low_poly_car" || /fence/i.test(tag);
    if (!blocks) return;
    duelHidden.push(o);
    o.visible = false;
  });
}

function restoreDuelOccluders() {
  duelHidden.splice(0).forEach(o => { o.visible = true; });
}

function duelBodyPoints(actor) {
  const wx = actor.wx ?? actor.group?.position?.x;
  const wz = actor.wz ?? actor.group?.position?.z;
  if (wx == null || wz == null || typeof World3D?.projectWorldPoint !== "function") return [];
  return [0.15, 1.05, 1.85].map(y => World3D.projectWorldPoint(wx, y, wz)).filter(Boolean);
}

function pointsInDuelFrame(points, cw, ch) {
  if (points.length < 6) return false;
  return points.every(p => p.x >= cw * 0.1 && p.x <= cw * 0.9 && p.y >= ch * 0.1 && p.y <= ch * 0.88);
}

function frameDuelCamera(ctx, pl, npc) {
  if (!ctx.camera) return;
  const canvas = document.getElementById("stage3d");
  const cw = canvas?.clientWidth || 1280;
  const ch = canvas?.clientHeight || 800;
  const midX = (pl.wx + npc.wx) * 0.5;
  const midZ = (pl.wz + npc.wz) * 0.5;
  let dist = 6.4;
  let camY = 2.45;
  const fov = 40;
  for (let pass = 0; pass < 16; pass++) {
    ctx.camera.position.set(midX, camY, midZ + dist);
    ctx.camera.lookAt(midX, 1.1, midZ);
    ctx.camera.fov = fov;
    ctx.camera.updateProjectionMatrix();
    ctx.camera.updateMatrixWorld(true);
    const pts = duelBodyPoints(pl).concat(duelBodyPoints(npc));
    if (pointsInDuelFrame(pts, cw, ch)) break;
    dist += 0.45;
    camY += 0.03;
  }
}

function measureDuelFraming() {
  const ctx = ctxGet?.();
  const d = state.duel;
  if (!ctx?.camera || !d?.active) return { pass: false, reasons: ["no_duel"] };
  const pl = ctx.actors.get("player");
  const npc = ctx.actors.get("npc_" + d.nid) || ctx.actors.get("npc_razor");
  if (!pl || !npc) return { pass: false, reasons: ["missing_actor"] };
  const canvas = document.getElementById("stage3d");
  const cw = canvas?.clientWidth || 1;
  const ch = canvas?.clientHeight || 1;
  const playerPts = duelBodyPoints(pl);
  const npcPts = duelBodyPoints(npc);
  const reasons = [];
  if (playerPts.length < 3) reasons.push("player_missing");
  if (npcPts.length < 3) reasons.push("npc_missing");
  const pass = pointsInDuelFrame(playerPts.concat(npcPts), cw, ch);
  if (!pass && !reasons.length) reasons.push("out_of_frame");
  return { pass, reasons, player: playerPts[1] || null, opponent: npcPts[1] || null };
}

function layoutDuelFighters(ctx, pl, npc) {
  const b = ctx.bounds;
  const cx = b ? (b.minX + b.maxX) * 0.5 : 0;
  const cz = b ? (b.minZ + b.maxZ) * 0.5 : 0;
  pl.wx = cx - 1.15;
  pl.wz = cz;
  npc.wx = cx + 1.15;
  npc.wz = cz;
  pl.group.position.set(pl.wx, 0, pl.wz);
  npc.group.position.set(npc.wx, 0, npc.wz);
  const dx = npc.wx - pl.wx;
  const dz = npc.wz - pl.wz;
  pl.group.rotation.y = Math.atan2(dx, dz);
  npc.group.rotation.y = Math.atan2(-dx, -dz);
}

function startDuel3D(nid, opts = {}) {
  const ctx = ctxGet?.();
  const pl = ctx?.actors?.get("player");
  if (!pl || !ctx.scene) return false;
  const opponent = ctx.actors.get("npc_" + nid);
  if (!opponent) return false;
  snapshotActorMaterials(pl);
  snapshotActorMaterials(opponent);
  restoreActorMaterials(pl);
  restoreActorMaterials(opponent);
  layoutDuelFighters(ctx, pl, opponent);
  hideDuelOccluders(ctx);
  ctx.actors.forEach((act, id) => {
    if (id === "player" || id === `npc_${nid}` || id === "dog") return;
    act.group.visible = false;
  });
  if (opponent.actions?.idle) {
    opponent.actions.idle.reset().setEffectiveWeight(1).fadeIn(0.12).play();
  }
  opponent._anim = "idle";
  frameDuelCamera(ctx, pl, opponent);
  const training = !!opts.training;
  const firstTo = opts.firstTo || (training ? 3 : 0);
  const razorFinale = !training && nid === "razor";
  state.duel = {
    active: true,
    nid,
    training,
    razorFinale,
    firstTo,
    swings: 0,
    startedAt: typeof performance !== "undefined" ? performance.now() : Date.now(),
    plHits: 0,
    npcHits: 0,
    storyTell: !!opts.storyTell,
    tell: 0,
    plHp: training ? 999 : (opts.hp || 100),
    npcHp: training ? 999 : (opts.npcHp || opts.hp || 100),
    plMax: training ? 999 : (opts.hp || 100),
    npcMax: training ? 999 : (opts.npcHp || opts.hp || 100),
    cd: 0,
    npcCd: 0,
    plBlock: 0,
    trail: null,
    opponentTrail: null,
    flashPl: 0,
    flashNpc: 0,
    plLunge: 0,
    npcLunge: 0,
    dodgeT: 0
  };
  document.getElementById("fightOverlay")?.classList.remove("active");
  const hud = document.getElementById("duel3dHud");
  const controls = hud?.querySelector(".duel-3d-actions");
  if (controls) {
    let push = document.getElementById("duelPush");
    if (!push) {
      push = document.createElement("button");
      push.type = "button";
      push.className = "btn secondary";
      push.id = "duelPush";
      push.dataset.i18n = "duel_push";
      push.onclick = () => { window._duelAttack = "push"; };
      controls.children[0]?.after(push);
    }
    push.textContent = t("duel_push");
  }
  hud?.classList.remove("hidden");
  document.getElementById("duel3dResult")?.classList.add("hidden");
  return true;
}

function ensureActorNpc(ctx, nid) {
  /* npc should exist from sync */
}

function stopDuel3D(win) {
  const d = state.duel;
  const wasTraining = d?.training;
  disposeChainTrail(d?.trail);
  disposeChainTrail(d?.opponentTrail);
  state.duel = null;
  restoreDuelOccluders();
  document.getElementById("duel3dHud")?.classList.add("hidden");
  const ctx = ctxGet?.();
  ctx?.actors?.forEach(act => {
    if (act.group) act.group.visible = true;
  });
  const reward = win ? 70 + Math.floor(Math.random() * 40) : 0;
  const res = document.getElementById("duel3dResult");
  if (res) {
    res.classList.remove("hidden");
    res.innerHTML = win
      ? `<b>${wasTraining ? t("duel_training_win") || "Training win!" : t("win_fight")}</b><div>${wasTraining ? "" : `+${reward} coins · +25 XP`}</div>`
      : `<b>${t("lose_fight")}</b><div>${t("fight_try_again")}</div>`;
    setTimeout(() => res.classList.add("hidden"), 3200);
  }
  if (d?.storyTell) window.MissingSignal?.onDuelEnd?.(!!win);
  else window._duel3dEnd?.(win);
}

function spawnChainTrail(ctx, fromX, fromZ, toX, toZ, opponent = false) {
  const links = new THREE.Group();
  const mat = new THREE.MeshStandardMaterial({
    color: opponent ? 0xffc28f : 0xbbfaff, emissive: opponent ? 0xff6a4e : 0x00bcee, emissiveIntensity: 1.05,
    metalness: 0.6, roughness: 0.4, transparent: true
  });
  const geometry = new THREE.TorusGeometry(0.115, 0.028, 8, 14);
  const reach = Math.hypot(toX - fromX, toZ - fromZ);
  const yaw = Math.atan2(toX - fromX, toZ - fromZ);
  links.position.set(fromX, 1.12, fromZ);
  links.rotation.y = yaw;
  links.userData.reach = reach;
  links.userData.material = mat;
  links.userData.geometry = geometry;
  for (let i = 0; i < Math.min(20, Math.max(8, Math.ceil(reach / 0.15))); i++) {
    const link = new THREE.Mesh(geometry, mat);
    link.scale.set(0.68, 1.3, 1);
    link.rotation.set(Math.PI / 2, i % 2 ? Math.PI / 2 : 0, 0);
    links.add(link);
  }
  ctx.scene.add(links);
  progressChainTrail(links, 0.016);
  return links;
}

function progressChainTrail(links, dt) {
  const lifetime = 0.46;
  const age = (links.userData.age || 0) + dt;
  links.userData.age = age;
  const flight = Math.min(1, age / 0.17);
  const fade = Math.max(0, 1 - Math.max(0, age - 0.18) / (lifetime - 0.18));
  links.userData.material.opacity = fade;
  links.children.forEach((link, index) => {
    const t = index / (links.children.length - 1);
    const arc = Math.sin(Math.PI * t) * (1 - 0.7 * flight);
    link.position.set(0.14 * (1 - t) + arc * 0.7, arc * 0.45, t * links.userData.reach * flight);
  });
  return age < lifetime;
}

function disposeChainTrail(links) {
  if (!links) return;
  links.removeFromParent();
  links.userData.geometry.dispose();
  links.userData.material.dispose();
}

function ensureHitMaterialSnap(mat) {
  if (!mat || mat.userData._hitSnap) return;
  mat.userData._hitSnap = {
    color: mat.color?.getHex?.() ?? 0xffffff,
    emissive: mat.emissive?.getHex?.() ?? 0x000000,
    emiI: mat.emissiveIntensity ?? 0,
    map: mat.map || null
  };
}

function snapshotActorMaterials(actor) {
  if (!actor?.group) return;
  actor.group.traverse(o => {
    if (!o.isMesh || !o.material) return;
    const mats = Array.isArray(o.material) ? o.material : [o.material];
    mats.forEach(m => ensureHitMaterialSnap(m));
  });
}

function restoreActorMaterials(actor) {
  if (!actor?.group) return;
  actor._hitFlash = 0;
  actor.group.traverse(o => {
    if (!o.isMesh || !o.material) return;
    const mats = Array.isArray(o.material) ? o.material : [o.material];
    mats.forEach(m => {
      const snap = m.userData._hitSnap;
      if (!snap) return;
      if (m.color) m.color.setHex(snap.color);
      if (snap.map) m.map = snap.map;
      if (m.emissive) {
        m.emissive.setHex(snap.emissive);
        m.emissiveIntensity = snap.emiI;
      }
      delete m.userData._hitFlashing;
    });
  });
}

function flashActor(actor, dur = 0.11) {
  if (!actor?.group) return;
  actor.group.traverse(o => {
    if (!o.isMesh || !o.material) return;
    const mats = Array.isArray(o.material) ? o.material : [o.material];
    mats.forEach(m => {
      if (!m.emissive) return;
      ensureHitMaterialSnap(m);
      if (m.userData._hitFlashing) return;
      m.userData._hitFlashing = true;
      m.emissive.set(0x66ddff);
      m.emissiveIntensity = Math.min(0.28, (m.userData._hitSnap?.emiI || 0) + 0.18);
    });
  });
  actor._hitFlash = dur;
}

function prepareDuelCapturePose(nid = "razor") {
  const ctx = ctxGet?.();
  if (!ctx?.actors) return false;
  if (!state.duel?.active) startDuel3D(nid, { training: true, firstTo: 3 });
  const d = state.duel;
  const pl = ctx.actors.get("player");
  const npc = ctx.actors.get("npc_" + nid) || ctx.actors.get("npc_razor");
  if (!pl || !npc || !d) return false;
  d.cd = 0.6;
  d.npcCd = 999;
  d.plLunge = 0.26;
  d.npcLunge = 0;
  disposeChainTrail(d.trail);
  d.trail = null;
  d.flashPl = 0;
  d.flashNpc = 0;
  snapshotActorMaterials(pl);
  snapshotActorMaterials(npc);
  restoreActorMaterials(pl);
  restoreActorMaterials(npc);
  pl._hitFlash = 0;
  npc._hitFlash = 0;
  layoutDuelFighters(ctx, pl, npc);
  hideDuelOccluders(ctx);
  pl._vy = 0;
  pl._onGround = true;
  pl.group.position.y = 0;
  pl.group.rotation.x = 0;
  pl.group.rotation.z = 0;
  npc.group.position.y = 0;
  npc.group.rotation.x = 0;
  npc.group.rotation.z = 0;
  hideDuelOccluders(ctx);
  ctx.actors.forEach((act, id) => {
    if (id === "player" || id === `npc_${nid}`) return;
    act.group.visible = false;
  });
  if (pl.actions?.run) pl.actions.run.reset().fadeIn(0.08).play();
  pl._spd = 2.4;
  if (npc.actions?.idle) npc.actions.idle.reset().fadeIn(0.08).play();
  frameDuelCamera(ctx, pl, npc);
  const canvas = document.getElementById("stage3d");
  const cw = canvas?.clientWidth || 1;
  const ch = canvas?.clientHeight || 1;
  const chestY = 1.12;
  const wx = pl.wx ?? pl.group.position.x;
  const wz = pl.wz ?? pl.group.position.z;
  let torso = null;
  if (typeof World3D?.projectWorldPoint === "function") {
    torso = World3D.projectWorldPoint(wx, chestY, wz);
  }
  window.__duelCaptureTorso = torso
    ? { px: torso.x, py: torso.y, cw, ch }
    : { px: cw * 0.5, py: ch * 0.42, cw, ch };
  return true;
}

function tickDuel(dt, ctx) {
  const d = state.duel;
  if (!d) return;
  const pl = ctx.actors.get("player");
  const npc = ctx.actors.get("npc_" + d.nid) || ctx.actors.get("npc_razor");
  if (!pl || !npc) return;
  d.cd = Math.max(0, d.cd - dt);
  d.npcCd = Math.max(0, d.npcCd - dt);
  d.plBlock = Math.max(0, d.plBlock - dt);
  d.plLunge = Math.max(0, d.plLunge - dt);
  d.npcLunge = Math.max(0, d.npcLunge - dt);
  d.dodgeT = Math.max(0, d.dodgeT - dt);
  d.flashPl = Math.max(0, d.flashPl - dt);
  d.flashNpc = Math.max(0, d.flashNpc - dt);
  if (d.trail && !progressChainTrail(d.trail, dt)) {
    disposeChainTrail(d.trail);
    d.trail = null;
  }
  if (d.opponentTrail && !progressChainTrail(d.opponentTrail, dt)) {
    disposeChainTrail(d.opponentTrail);
    d.opponentTrail = null;
  }
  [pl, npc].forEach(a => {
    if (a._hitFlash > 0) {
      a._hitFlash -= dt;
      if (a._hitFlash <= 0) restoreActorMaterials(a);
    }
  });
  if (window._duelAttack && d.cd <= 0) {
    if (d.storyTell && d.tell > 0) {
      window._duelAttack = false;
      d.cd = 0.35;
    } else {
    const chain = window._duelAttack !== "push";
    if (!chain && Math.hypot(npc.wx - pl.wx, npc.wz - pl.wz) > 2.5) {
      window._duelAttack = false;
      d.cd = 0.25;
      return;
    }
    const dmg = (chain ? 12 : 9) + Math.floor(Math.random() * 8);
    if (d.training) d.plHits += 1;
    else d.npcHp -= dmg;
    d.plLunge = 0.32;
    const dx = npc.wx - pl.wx;
    const dz = npc.wz - pl.wz;
    const len = Math.hypot(dx, dz) || 1;
    pl.wx += (dx / len) * 0.35;
    pl.wz += (dz / len) * 0.35;
    pl.group.position.set(pl.wx, pl.group.position.y, pl.wz);
    npc.wx -= (dx / len) * 0.55;
    npc.wz -= (dz / len) * 0.55;
    npc.group.position.set(npc.wx, 0, npc.wz);
    disposeChainTrail(d.trail);
    d.trail = chain ? spawnChainTrail(ctx, pl.wx, pl.wz, npc.wx, npc.wz) : null;
    flashActor(npc, 0.11);
    d.flashNpc = 0.11;
    fadeEmote(pl, "interact");
    window._duelAttack = false;
    d.swings = (d.swings || 0) + 1;
    d.cd = d.razorFinale ? 0.7 : 0.55;
    }
  }
  if (window._duelDodge) {
    d.dodgeT = 0.85;
    const side = pl.group.rotation.y + Math.PI / 2;
    pl.wx += Math.sin(side) * 0.9;
    pl.wz += Math.cos(side) * 0.9;
    pl.group.position.set(pl.wx, pl.group.position.y, pl.wz);
    fadeEmote(pl, "walk");
    window._duelDodge = false;
  }
  if (window._duelBlock) {
    d.plBlock = 1.1;
    pl.group.rotation.x = -0.12;
    window._duelBlock = false;
  } else if (d.plBlock <= 0) {
    pl.group.rotation.x *= 0.85;
  }
  const hud = document.getElementById("duel3dHud");
  if (d.storyTell && d.tell > 0) {
    d.tell -= dt;
    hud?.classList.add("duel-tell");
    if (d.tell <= 0) {
      hud?.classList.remove("duel-tell");
      const answered = d.dodgeT > 0 || d.plBlock > 0;
      disposeChainTrail(d.opponentTrail);
      d.opponentTrail = spawnChainTrail(ctx, npc.wx, npc.wz, pl.wx, pl.wz, true);
      fadeEmote(npc, "interact");
      if (!answered && !d.training) {
        d.plHp -= 10;
        flashActor(pl, 0.11);
        d.flashPl = 0.11;
      }
    }
  } else if (d.npcCd <= 0 && d.npcHp > 0) {
    d.npcCd = d.storyTell ? 1.7 : 1.15;
    if (d.storyTell) {
      d.tell = 0.7;
      hud?.classList.add("duel-tell");
      const banner = hud?.querySelector(".duel-tell-banner");
      if (banner) banner.textContent = window.t?.("duel_tell") && window.t("duel_tell") !== "duel_tell"
        ? window.t("duel_tell")
        : (document.documentElement.lang === "da" ? "Han svinger!" : document.documentElement.lang === "en" ? "He winds up!" : "Он замахивается!");
    }
    d.npcLunge = 0.28;
    if (!d.storyTell) {
      disposeChainTrail(d.opponentTrail);
      d.opponentTrail = spawnChainTrail(ctx, npc.wx, npc.wz, pl.wx, pl.wz, true);
    }
    if (!d.storyTell && d.dodgeT <= 0 && d.plBlock <= 0) {
      let dmg = 8 + Math.floor(Math.random() * 6);
      if (d.plBlock > 0) dmg = Math.floor(dmg * 0.25);
      if (d.training) d.npcHits += 1;
      else d.plHp -= dmg;
      const dx = pl.wx - npc.wx;
      const dz = pl.wz - npc.wz;
      const len = Math.hypot(dx, dz) || 1;
      pl.wx += (dx / len) * 0.22;
      pl.wz += (dz / len) * 0.22;
      pl.group.position.set(pl.wx, pl.group.position.y, pl.wz);
      flashActor(pl, 0.11);
      d.flashPl = 0.11;
    }
    fadeEmote(npc, "interact");
  }
  npc.group.lookAt(pl.group.position);
  if (d.training) {
    if (d.plHits >= d.firstTo) stopDuel3D(true);
    else if (d.npcHits >= d.firstTo) stopDuel3D(false);
  } else {
    if (d.plHp <= 0) stopDuel3D(false);
    else if (d.npcHp <= 0) {
      const elapsed = (typeof performance !== "undefined" ? performance.now() : Date.now()) - (d.startedAt || 0);
      const held = d.razorFinale && ((d.swings || 0) < 4 || elapsed < 2500);
      if (held) d.npcHp = 1;
      else stopDuel3D(true);
    }
  }
  if (state.duel?.active) frameDuelCamera(ctx, pl, npc);
}

function fadeEmote(actor, name) {
  if (actor && name === "interact") actor._gestureUntil = performance.now() + 370;
  if (actor?.actions?.[name]) {
    actor.actions[name].reset().fadeIn(0.08).play();
  }
}

function updateDuelHpBars(ctx) {
  const d = state.duel;
  if (!d) return;
  const pl = ctx.actors?.get("player");
  const npc = ctx.actors?.get("npc_" + d.nid) || ctx.actors?.get("npc_razor");
  const proj = (a, y) => {
    if (!a || !ctx.camera) return null;
    const v = new THREE.Vector3(a.wx, y, a.wz);
    v.project(ctx.camera);
    const canvas = document.getElementById("stage3d");
    if (!canvas) return null;
    return { x: (v.x * 0.5 + 0.5) * canvas.clientWidth, y: (-v.y * 0.5 + 0.5) * canvas.clientHeight };
  };
  const p1 = proj(pl, 1.85);
  const p2 = proj(npc, 1.85);
  const hud = document.getElementById("duel3dHud");
  if (!hud || !p1 || !p2) return;
  const hpP = hud.querySelector(".duel-hp-player");
  const hpN = hud.querySelector(".duel-hp-npc");
  if (hpP) hpP.style.cssText = `left:${p1.x}px;top:${p1.y}px;width:64px;`;
  if (hpN) hpN.style.cssText = `left:${p2.x}px;top:${p2.y}px;width:64px;`;
  const pct = (hp, max) => `${Math.max(0, Math.min(100, (hp / (max || 1)) * 100))}%`;
  if (hpP) hpP.style.setProperty("--w", pct(d.plHp, d.plMax));
  if (hpN) hpN.style.setProperty("--w", pct(d.npcHp, d.npcMax));
}

function throwFetchBall() {
  const ctx = ctxGet?.();
  const pl = ctx?.actors?.get("player");
  const dog = ctx?.actors?.get("dog");
  if (!pl || !dog || !ctx.scene) return false;
  const ball = new THREE.Mesh(
    new THREE.SphereGeometry(0.12, 12, 12),
    new THREE.MeshStandardMaterial({ color: 0xff00aa, emissive: 0xff0066, emissiveIntensity: 0.6 })
  );
  ctx.scene.add(ball);
  const tx = pl.wx + Math.sin(pl.group.rotation.y) * 4;
  const tz = pl.wz + Math.cos(pl.group.rotation.y) * 4;
  state.fetch = { active: true, ball, tx, tz, t: 0, phase: "fly" };
  return true;
}

function tickFetch(dt, ctx) {
  const f = state.fetch;
  if (!f) return;
  const dog = ctx.actors.get("dog");
  const pl = ctx.actors.get("player");
  if (!dog || !pl) return;
  f.t += dt;
  if (f.phase === "fly") {
    f.ball.position.x += (f.tx - f.ball.position.x) * dt * 4;
    f.ball.position.z += (f.tz - f.ball.position.z) * dt * 4;
    f.ball.position.y = 0.2 + Math.sin(f.t * 8) * 0.15;
    if (f.t > 0.55) f.phase = "chase";
  } else {
    const dx = f.ball.position.x - dog.wx;
    const dz = f.ball.position.z - dog.wz;
    const dist = Math.hypot(dx, dz);
    dog.wx += (dx / (dist || 1)) * dt * 5.5;
    dog.wz += (dz / (dist || 1)) * dt * 5.5;
    dog.group.position.set(dog.wx, 0, dog.wz);
    dog._spd = 2.2;
    if (dist < 0.35) {
      f.ball.removeFromParent();
      state.fetch = null;
      window._fetchDone?.();
    }
  }
}

function rebuildDecorGhost(ctx) {
  if (state.decor.ghost) state.decor.ghost.removeFromParent();
  state.decor.ghost = buildFurnitureMesh(state.decor.pick);
  state.decor.ghost.traverse(o => {
    if (!o.isMesh || !o.material) return;
    const mats = Array.isArray(o.material) ? o.material : [o.material];
    mats.forEach(m => {
      m.transparent = true;
      m.opacity = 0.58;
      m.depthWrite = false;
      if (m.emissive) m.emissiveIntensity = Math.max(m.emissiveIntensity ?? 0, 0.35);
    });
  });
  state.decor.ghost.rotation.y = state.decor.rot;
  state.decor.ghost.visible = false;
  ctx.locationRoot.add(state.decor.ghost);
}

function setDecorPick(id) {
  if (!FURNITURE_CATALOG.some(f => f.id === id)) return;
  state.decor.pick = id;
  const ctx = ctxGet?.();
  if (state.decor.mode && ctx?.locationRoot) rebuildDecorGhost(ctx);
  paintDecorToolbar();
}

function setDecorGhostAt(wx, wz) {
  const ctx = ctxGet?.();
  if (!ctx?.locationRoot || ctx.currentLoc !== "room") return false;
  if (!state.decor.ghost) rebuildDecorGhost(ctx);
  if (!state.decor.ghost) return false;
  state.decor.ghost.position.set(wx, 0, wz);
  state.decor.ghost.rotation.y = state.decor.rot;
  state.decor.ghost.visible = true;
  return true;
}

function setDecorGhostScreenCenter() {
  const ctx = ctxGet?.();
  const canvas = document.getElementById("stage3d");
  if (!canvas || !ctx?.camera || !ctx.locationRoot || ctx.currentLoc !== "room") return false;
  const rc = new THREE.Raycaster();
  rc.setFromCamera(new THREE.Vector2(0, -0.08), ctx.camera);
  const hits = rc.intersectObject(ctx.locationRoot, true);
  const hit = hits.find(h => {
    if (h.point.y < 0.02 || h.point.y > 0.38) return false;
    let o = h.object;
    while (o) {
      if (o.userData?.isActor) return false;
      o = o.parent;
    }
    return true;
  });
  if (!hit) return false;
  return setDecorGhostAt(hit.point.x, hit.point.z);
}

const DECOR_LABELS = {
  ru: ["Диван", "Пуф", "Лампа", "Постер", "Ковёр", "Растение", "Стеллаж", "Гитара", "ТВ", "Кровать", "Неон", "Череп", "Блок"],
  da: ["Sofa", "Sækkestol", "Lampe", "Plakat", "Tæppe", "Plante", "Reol", "Guitar", "TV", "Seng", "Neon", "Kranie", "Blok"]
};

function paintDecorToolbar() {
  let toolbar = document.getElementById("roomBuildToolbar");
  if (!toolbar && state.decor.mode) {
    toolbar = document.createElement("div");
    toolbar.id = "roomBuildToolbar";
    toolbar.className = "room-build-toolbar";
    document.body.append(toolbar);
  }
  if (!toolbar) return;
  toolbar.hidden = !state.decor.mode;
  if (toolbar.hidden) return;
  const lang = window.getLanguage?.() || "ru";
  const labels = {
    ru: ["Переместить", "Разобрать", "Повернуть", "Готово"],
    en: ["Move", "Remove", "Rotate", "Done"],
    da: ["Flyt", "Fjern", "Drej", "Færdig"]
  }[lang];
  const button = (label, action, active) => {
    const btn = document.createElement("button");
    btn.type = "button";
    btn.className = "btn secondary";
    btn.textContent = label;
    if (active !== undefined) btn.setAttribute("aria-pressed", String(active));
    btn.onclick = action;
    return btn;
  };
  toolbar.replaceChildren(...FURNITURE_CATALOG.map((item, index) =>
    button(DECOR_LABELS[lang]?.[index] || item.label, () => {
      clearDecorSelection();
      state.decor.tool = "place";
      setDecorPick(item.id);
      placeDecorNearPlayer(item);
    }, state.decor.tool === "place" && state.decor.pick === item.id)
  ), ...["move", "remove"].map((tool, i) => button(labels[i], () => {
    clearDecorSelection();
    state.decor.status = "";
    state.decor.tool = tool;
    if (state.decor.ghost) state.decor.ghost.visible = false;
    paintDecorToolbar();
  }, state.decor.tool === tool)),
  button(labels[2], () => handleDecorKey("r")),
  button(labels[3], () => window.toggleRoomDecor?.()));
  const status = document.createElement("p");
  status.className = "room-build-status";
  status.setAttribute("role", "status");
  status.textContent = state.decor.status;
  toolbar.append(status);
}

function placeDecorNearPlayer(item) {
  const ctx = ctxGet?.();
  const player = ctx?.actors?.get("player");
  if (!player || !ctx?.bounds) return;
  const yaw = player.group.rotation.y;
  const shapes = [[2, 0], [2, -1.5], [2, 1.5], [3.1, 0], [1.4, -2.35], [1.4, 2.35], [-1.8, 0]];
  const spots = shapes.map(([forward, side]) => ({
    x: Math.round((player.wx + Math.sin(yaw) * forward + Math.cos(yaw) * side) * 2) / 2,
    z: Math.round((player.wz + Math.cos(yaw) * forward - Math.sin(yaw) * side) * 2) / 2
  }));
  const items = loadDecor();
  const { minX, maxX, minZ, maxZ } = ctx.bounds;
  const spot = spots.find(({ x, z }) =>
    x > minX + 0.85 && x < maxX - 0.85 && z > minZ + 0.85 && z < maxZ - 0.85 &&
    !ctx.isBlockedAt?.(x, z) && ctx.canBuildAt?.(x, z) !== false &&
    !items.some(candidate => Math.hypot(candidate.x - x, candidate.z - z) < 1));
  const lang = window.getLanguage?.() || "ru";
  const label = DECOR_LABELS[lang]?.[FURNITURE_CATALOG.indexOf(item)] || item.label;
  const text = {
    ru: [`${label}: поставлено`, "Подойди к свободному месту", "В комнате уже 12 предметов"],
    en: [`${label} placed`, "Walk to a clear space", "The room already has 12 items"],
    da: [`${label} placeret`, "Gå hen til et ledigt sted", "Der er allerede 12 ting i værelset"]
  }[lang];
  const placed = spot && placeDecorAt(spot.x, spot.z, item.id);
  state.decor.status = text[placed ? 0 : items.length >= 12 ? 2 : 1];
  paintDecorToolbar();
  if (placed) window.AudioManager?.playSfx?.("interact");
}

function clearDecorSelection() {
  if (state.decor.selected) setDecorHighlight(state.decor.selected, false);
  state.decor.selected = null;
}

function setDecorMode(on) {
  state.decor.mode = on;
  document.body.classList.toggle("room-building", on);
  if (!on) {
    clearDecorSelection();
    state.decor.tool = "place";
    state.decor.status = "";
  }
  paintDecorToolbar();
  const ctx = ctxGet?.();
  if (!ctx?.locationRoot || ctx.currentLoc !== "room") return;
  if (on) {
    if (!state.decor.ghost) rebuildDecorGhost(ctx);
    if (!state.decor.keyHandler) {
      state.decor.keyHandler = e => {
        if (!state.decor.mode || e.target?.matches?.("input, textarea")) return;
        handleDecorKey(e.key);
      };
      window.addEventListener("keydown", state.decor.keyHandler);
    }

  } else {
    if (state.decor.ghost) {
      state.decor.ghost.removeFromParent();
      state.decor.ghost = null;
    }
    if (state.decor.selected) {
      setDecorHighlight(state.decor.selected, false);
      state.decor.selected = null;
    }
    setHud("");
  }
}

function rayFloorFromEvent(e, ctx) {
  const canvas = document.getElementById("stage3d");
  if (!canvas || !ctx.camera) return null;
  const rect = canvas.getBoundingClientRect();
  const x = ((e.clientX - rect.left) / rect.width) * 2 - 1;
  const y = -((e.clientY - rect.top) / rect.height) * 2 + 1;
  const rc = new THREE.Raycaster();
  rc.setFromCamera(new THREE.Vector2(x, y), ctx.camera);
  const floor = ctx.locationRoot?.getObjectByName?.("floor") || ctx.locationRoot?.children?.find(c => c.isMesh);
  const hits = rc.intersectObject(ctx.locationRoot, true);
  const hit = hits.find(h => h.object.isMesh && Math.abs(h.face?.normal?.y ?? 1) > 0.5);
  return hit?.point || null;
}

function updateDecorGhostFromEvent(e) {
  if (!state.decor.mode || state.decor.tool !== "place") return;
  const ctx = ctxGet?.();
  if (!ctx?.locationRoot || !state.decor.ghost) return;
  const pt = rayFloorFromEvent(e, ctx);
  if (!pt) return;
  const snap = 0.5;
  state.decor.ghost.position.set(
    Math.round(pt.x / snap) * snap,
    0,
    Math.round(pt.z / snap) * snap
  );
  state.decor.ghost.rotation.y = state.decor.rot;
  state.decor.ghost.visible = true;
}

function decorPointerDown(wx, wz, raycaster) {
  const decor = state.decor;
  if (!decor.mode || !decor.group) return false;
  const hit = raycaster?.intersectObject(decor.group, true)[0];
  let item = hit?.object;
  while (item && item.parent !== decor.group) item = item.parent;
  if (item) {
    if (decor.tool === "place" && decor.pick === "block" && item.userData.decorType === "block") {
      const height = item.position.y + 0.5;
      if (height <= 2) placeDecorAt(item.position.x, item.position.z, "block", height);
      return true;
    }
    clearDecorSelection();
    decor.selected = item;
    if (decor.tool === "remove") handleDecorKey("Delete");
    else setDecorHighlight(item, true);
    return true;
  }
  if (decor.tool === "remove") return true;
  if (decor.tool !== "move") return false;
  if (!decor.selected) return true;
  const stored = loadDecor();
  const index = decor.selected.userData.decorIndex;
  if (stored[index]) {
    const x = Math.round(wx * 2) / 2;
    const z = Math.round(wz * 2) / 2;
    stored[index] = { ...stored[index], x, z, y: 0 };
    saveDecor(stored);
    decor.selected.position.set(x, 0, z);
  }
  clearDecorSelection();
  return true;
}

function handleDecorKey(key) {
  if (!state.decor.mode) return;
  const k = key.toLowerCase();
  if (k === "r") {
    state.decor.rot = ((state.decor.selected?.rotation.y ?? state.decor.rot) + Math.PI / 2) % (2 * Math.PI);
    if (state.decor.ghost) state.decor.ghost.rotation.y = state.decor.rot;
    if (state.decor.selected) {
      state.decor.selected.rotation.y = state.decor.rot;
      const idx = state.decor.selected.userData.decorIndex;
      const items = loadDecor();
      if (items[idx]) {
        items[idx].rot = state.decor.rot;
        saveDecor(items);
      }
    }
  } else if (key === "[" || key === "]") {
    const ids = FURNITURE_CATALOG.map(f => f.id);
    let i = ids.indexOf(state.decor.pick);
    i = key === "[" ? (i - 1 + ids.length) % ids.length : (i + 1) % ids.length;
    state.decor.tool = "place";
    clearDecorSelection();
    setDecorPick(ids[i]);
  } else if (key === "Delete" || key === "Backspace") {
    if (!state.decor.selected) return;
    const idx = state.decor.selected.userData.decorIndex;
    const items = loadDecor().filter((_, j) => j !== idx);
    saveDecor(items);
    state.decor.selected.removeFromParent();
    state.decor.selected = null;
    refreshDecorMeshes();
  }
}

function placeDecorAt(wx, wz, type, y = 0) {
  const items = loadDecor();
  if (items.length >= 12) return false;
  const snap = 0.5;
  const pick = type || state.decor.pick;
  const item = {
    type: pick,
    x: Math.round(wx / snap) * snap,
    z: Math.round(wz / snap) * snap,
    y,
    rot: state.decor.rot
  };
  items.push(item);
  saveDecor(items);
  window.StoryEngine?.fireStoryEvent?.("decor_placed");
  if (state.decor.group) spawnDecorMesh(state.decor.group, item, items.length - 1);
  state.decor.rot = 0;
  return true;
}

function snapHeroCosmetics(bare) {
  const ctx = ctxGet?.();
  const pl = ctx?.actors?.get("player");
  if (!pl) return;
  pl._shopBare = bare;
  window.World3D?.applyHeroCosmetics?.(bare ? [] : (window.me?.owned || []), window.me?.equipped || {});
}

function cycleJukebox() {
  state.jukeboxTrack = (state.jukeboxTrack + 1) % 3;
  try { localStorage.setItem("punkme_jukebox", String(state.jukeboxTrack)); } catch (e) {}
  playJukeboxTrack(state.jukeboxTrack);
  return state.jukeboxTrack;
}

function playJukeboxTrack(track) {
  const buckets = ["street", "city", "roof"];
  const bucket = buckets[track] || buckets[0];
  window.AudioManager?.unlockAudio?.();
  window.AudioManager?.setLocationMusic?.(bucket, { jukebox: true });
  window.AudioManager?.playSfx?.("ui_click");
}

function t(key) {
  return typeof window.t === "function" ? window.t(key) : key;
}
