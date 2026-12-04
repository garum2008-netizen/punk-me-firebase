import * as THREE from "three";

const LABELS = {
  ru: ["Открыть холодильник", "Закрыть холодильник", "Взять продукты", "Взять кастрюлю", "Поставить кастрюлю", "Приготовить суп", "Взять суп", "Поесть", "Взять кофе", "Пить кофе", "Сесть", "Лечь", "Спать", "Встать", "Готовится…", "Готово", "Строить", "Учиться", "Читаю…", "Урок завершён · +15 XP", "Открыть лавку", "Посмотреть работу", "Спит…", "Помахать"],
  en: ["Open fridge", "Close fridge", "Take ingredients", "Pick up pot", "Put pot on stove", "Cook soup", "Take soup", "Eat", "Take coffee", "Drink coffee", "Sit", "Lie down", "Sleep", "Get up", "Cooking…", "Ready", "Build", "Study", "Reading…", "Lesson complete · +15 XP", "Open shop", "Look for work", "Sleeping…", "Wave"],
  da: ["Åbn køleskab", "Luk køleskab", "Tag ingredienser", "Tag gryden", "Sæt gryden på komfuret", "Lav suppe", "Tag suppen", "Spis", "Tag kaffe", "Drik kaffe", "Sæt dig", "Læg dig", "Sov", "Rejs dig", "Tilbereder…", "Klar", "Byg", "Studér", "Læser…", "Lektion fuldført · +15 XP", "Åbn butikken", "Find arbejde", "Sover…", "Vink"]
};
const KEYS = ["open", "close", "ingredients", "pot", "place", "cook", "take", "eat", "coffee", "drink", "sit", "lie", "sleep", "stand", "cooking", "ready", "build", "study", "studying", "studied", "shop", "work", "sleeping", "wave"];
const DEFAULT_CHAIR = { x: 0.85, y: 0.56, z: 1.16, yaw: Math.PI };
const BED = { x: -3, y: 0.49, z: 2.2, yaw: Math.PI / 2 };
const FRIDGE = { x: -4.35, z: -4.05 };
const POT = { x: 2.1, y: 0.91, z: -4.06 };
const STOVE = { x: -0.35, y: 0.96, z: -3.95 };
const DESK_SEAT = { x: 3.2, y: 0.53, z: -0.02, yaw: Math.PI };
const STREET_SHOP = { x: -5.8, z: -4.25 };
const WORK_BOARD = { x: 5.2, z: -2.6 };
const COFFEE = { x: 2.85, y: 0.91, z: -4.07 };
const objects = {};
const handMesh = new THREE.Group();
const EASE = 12;

let root;
let loc;
let fridgeOpen = false;
let potState = "counter";
let ingredients = false;
let meal = "empty";
let carrying = "";
let mealReadyAt = 0;
let pose = null;
let gesture = null;
let actions = [];
let lastBar = "";
let actor;

const colors = { pot: 0x939ba8, ingredients: 0xf3bd59, soup: 0xe59a50, coffee: 0xa06040 };

function makeItem(type) {
  const size = { pot: 0.19, ingredients: 0.1, soup: 0.13, coffee: 0.075 }[type];
  const height = { pot: 0.19, ingredients: 0.18, soup: 0.08, coffee: 0.16 }[type];
  const mat = new THREE.MeshStandardMaterial({ color: colors[type], roughness: 0.55 });
  const group = new THREE.Group();
  const body = new THREE.Mesh(new THREE.CylinderGeometry(size, size * 0.83, height, 16, 1, true), mat);
  body.material.side = THREE.DoubleSide;
  body.position.y = height / 2;
  const bottom = new THREE.Mesh(new THREE.CylinderGeometry(size * 0.86, size * 0.83, 0.02, 16), mat);
  bottom.position.y = 0.025;
  group.add(body, bottom);
  if (type !== "ingredients") {
    const handle = new THREE.Mesh(new THREE.TorusGeometry(size * 0.46, 0.017, 6, 12), mat);
    handle.position.set(size, height * 0.62, 0);
    group.add(handle);
  }
  return group;
}

export function resetHomeActions(location, sceneRoot) {
  handMesh.removeFromParent();
  root = sceneRoot;
  loc = location;
  actor = null;
  pose = null;
  gesture = null;
  actions = [];
  lastBar = "";
  paintActions();
  if (loc !== "kitchen") return;
  fridgeOpen = false;
  objects.door = root.getObjectByName("home-fridge-door");
  for (const type of Object.keys(colors)) {
    objects[type] = makeItem(type);
    root.add(objects[type]);
  }
}

function nearby(target, range = 1.55) {
  return Math.hypot(actor.wx - target.x, actor.wz - target.z) <= range;
}

function performGesture(kind) {
  gesture = { kind, until: performance.now() + (kind === "drink" || kind === "eat" ? 1100 : 550) };
}

function labelFor(key) {
  const lang = window.getLanguage?.() || "ru";
  return (LABELS[lang] || LABELS.en)[KEYS.indexOf(key)];
}

function finishStudy() {
  const player = window.me;
  if (!player?.stats || player.stats.studyLesson) return;
  player.stats.studyLesson = true;
  player.xp = (player.xp || 0) + 15;
  const xp = document.getElementById("xp");
  if (xp) xp.textContent = player.xp;
  window.saveMe?.();
  (window.toast || (() => {}))(labelFor("studied"));
}

function getUp() {
  for (const [bone, rest] of pose?.bones || []) bone.rotation.x = rest;
  pose = null;
  if (actor) {
    actor.group.position.set(actor.wx, 0, actor.wz);
    actor.group.rotation.x = 0;
    actor.group.rotation.z = 0;
  }
}

export function cancelHomePose() {
  if (pose) getUp();
}

function choices() {
  if (!actor || window.me?._decorMode || window.__punkIsCleanCapture?.()) return [];
  if (pose) {
    if (pose.kind === "lie") return [["stand", getUp], ["sleep", () => { pose.kind = "sleep"; }]];
    if (pose.kind === "study" && pose.finishAt) return [["stand", getUp], ["studying", null]];
    if (pose.kind === "sleep") return [["stand", getUp], ["sleeping", null]];
    return [["stand", getUp]];
  }
  if (loc === "room") {
    const list = [];
    if (nearby(BED, 1.85)) list.push(["lie", () => { pose = { ...BED, kind: "lie" }; }]);
    if (nearby(DESK_SEAT, 1.25)) list.push(["study", () => {
      pose = { ...DESK_SEAT, kind: "study", finishAt: performance.now() + 5200 };
    }]);
    list.push(["build", () => window.toggleRoomDecor?.()]);
    return list;
  }
  if (loc === "street") {
    const list = [];
    if (nearby(STREET_SHOP, 1.65)) list.push(["shop", () => window.openModal?.("shopModal")]);
    list.push(["wave", () => { actor._gestureUntil = performance.now() + 1550; }]);
    return list;
  }
  if (loc === "city" && nearby(WORK_BOARD, 1.65)) return [["work", () => window.openJobPanel?.()]];
  if (loc !== "kitchen") return [];
  const list = [];
  if (carrying === "soup") list.push(["eat", () => { performGesture("eat"); carrying = ""; meal = "empty"; }]);
  if (carrying === "coffee") list.push(["drink", () => { performGesture("drink"); carrying = ""; }]);
  if (nearby(FRIDGE)) {
    list.push([fridgeOpen ? "close" : "open", () => { fridgeOpen = !fridgeOpen; performGesture("reach"); }]);
    if (fridgeOpen && !ingredients && meal === "empty") {
      list.unshift(["ingredients", () => { ingredients = true; performGesture("reach"); }]);
    }
  }
  if (potState === "counter" && !carrying && nearby(POT)) {
    list.push(["pot", () => { potState = "carried"; carrying = "pot"; }]);
  }
  if (nearby(STOVE)) {
    if (carrying === "pot") list.push(["place", () => { potState = "stove"; carrying = ""; performGesture("reach"); }]);
    if (potState === "stove" && ingredients && meal === "empty") {
      list.push(["cook", () => {
        ingredients = false;
        meal = "cooking";
        mealReadyAt = performance.now() + 2400;
        performGesture("reach");
      }]);
    }
    if (meal === "cooking") list.push(["cooking", null]);
    if (meal === "ready" && !carrying) list.push(["take", () => { carrying = "soup"; meal = "served"; }]);
  }
  if (!carrying && nearby(COFFEE, 1.3)) list.push(["coffee", () => { carrying = "coffee"; }]);
  if (nearby(DEFAULT_CHAIR, 1.05)) list.push(["sit", () => { pose = { ...DEFAULT_CHAIR, kind: "sit" }; }]);
  return list;
}

function paintActions() {
  let bar = document.getElementById("homeActionBar");
  if (!bar && actions.length) {
    bar = document.createElement("div");
    bar.id = "homeActionBar";
    bar.className = "home-action-bar";
    document.body.append(bar);
  }
  if (!bar) return;
  const lang = window.getLanguage?.() || "ru";
  const key = lang + actions.map(([id]) => id).join("/");
  if (lastBar === key) return;
  lastBar = key;
  bar.hidden = !actions.length;
  bar.replaceChildren(...actions.map(([id, action], index) => {
    const btn = document.createElement("button");
    btn.type = "button";
    btn.className = "btn secondary";
    btn.textContent = labelFor(id);
    btn.disabled = !action;
    btn.onclick = () => actions[index]?.[1]?.();
    return btn;
  }));
}

export function useHomeAction() {
  const choice = choices().find(([id, action]) => id !== "build" && id !== "wave" && action);
  if (!choice) return false;
  choice[1]();
  return true;
}

function updateKitchen(dt) {
  if (objects.door) objects.door.rotation.y = THREE.MathUtils.damp(objects.door.rotation.y, fridgeOpen ? -1.65 : 0, 10, dt);
  const pot = potState === "counter" ? POT : STOVE;
  objects.pot.position.set(pot.x, pot.y, pot.z);
  objects.pot.visible = potState !== "carried";
  objects.ingredients.position.set(-4.3, 0.97, -3.98);
  objects.ingredients.visible = fridgeOpen && !ingredients && meal === "empty";
  objects.soup.position.set(STOVE.x, STOVE.y + 0.14, STOVE.z);
  objects.soup.visible = meal === "ready" || meal === "cooking";
  objects.coffee.position.set(COFFEE.x, COFFEE.y, COFFEE.z);
  objects.coffee.visible = carrying !== "coffee";
}

function updateCarry(now) {
  const kind = carrying || (gesture?.kind === "drink" ? "coffee" : gesture?.kind === "eat" ? "soup" : "");
  if (!kind || !actor) {
    if (actor && handMesh.parent === actor.group) {
      const proc = actor._proc;
      if (proc?.bones.rightArm) proc.bones.rightArm.rotation.x = proc.rest.rightArmX;
      if (proc?.bones.rightForeArm) proc.bones.rightForeArm.rotation.x = proc.rest.rightForeArmX;
    }
    handMesh.removeFromParent();
    return;
  }
  if (handMesh.parent !== actor.group) actor.group.add(handMesh);
  if (handMesh.userData.kind !== kind) {
    handMesh.clear();
    handMesh.add(makeItem(kind));
    handMesh.userData.kind = kind;
  }
  const sip = gesture?.kind === "drink" || gesture?.kind === "eat";
  const lift = sip ? Math.sin(Math.PI * THREE.MathUtils.clamp((gesture.until - now) / 1100, 0, 1)) : 0;
  handMesh.position.set(-0.27 + lift * 0.16, 0.96 + lift * 0.43, 0.29);
  handMesh.rotation.x = -lift * 0.48;
  const proc = actor._proc;
  if (proc?.bones.rightArm) proc.bones.rightArm.rotation.x = proc.rest.rightArmX - 0.3 - lift * 0.65;
  if (proc?.bones.rightForeArm) proc.bones.rightForeArm.rotation.x = proc.rest.rightForeArmX - 0.6 - lift * 0.55;
}

function updatePose(dt) {
  if (!pose || !actor) return;
  actor.group.rotation.y = pose.yaw;
  if (pose.kind === "sit" || pose.kind === "study") {
    actor.group.position.set(pose.x, pose.y - 0.56, pose.z);
    const bends = { LeftUpLeg: -1.35, RightUpLeg: -1.35, LeftLeg: 1.35, RightLeg: 1.35 };
    if (pose.actor !== actor) {
      pose.actor = actor;
      pose.bones = [];
      actor.root.traverse(bone => {
        if (!bone.isBone) return;
        const key = Object.keys(bends).find(name => bone.name.endsWith(name));
        if (key) pose.bones.push([bone, bone.rotation.x, bends[key]]);
      });
    }
    pose.blend = THREE.MathUtils.damp(pose.blend || 0, 1, EASE, dt);
    for (const [bone, rest, bend] of pose.bones) bone.rotation.x = rest + bend * pose.blend;
    const rig = actor._proc;
    if (pose.kind === "study" && rig?.bones?.head) {
      rig.bones.head.rotation.x = rig.rest.headX + 0.19 + Math.sin(performance.now() * 0.002) * 0.06;
    }
  } else {
    actor.group.position.set(pose.x + 0.85, pose.y + 0.14, pose.z);
    actor.group.rotation.x = -Math.PI / 2 + (pose.kind === "sleep" ? Math.sin(performance.now() * 0.002) * 0.012 : 0);
  }
}

export function tickHomeActions(dt, player) {
  actor = player;
  const now = performance.now();
  if (pose?.kind === "study" && pose.finishAt && now >= pose.finishAt) {
    pose.finishAt = 0;
    finishStudy();
  }
  if (gesture && gesture.until <= now) gesture = null;
  if (meal === "cooking" && mealReadyAt <= now) meal = "ready";
  if (loc === "kitchen") updateKitchen(dt);
  updatePose(dt);
  updateCarry(now);
  actions = choices();
  paintActions();
}
