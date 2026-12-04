import * as THREE from "three";

const NIGHT_ART = "assets/environment/pumpkingrad-night.webp";
const panelMaterial = new THREE.MeshStandardMaterial({ color: 0x281936, roughness: 0.84 });
const metal = new THREE.MeshStandardMaterial({ color: 0x303443, roughness: 0.62, metalness: 0.58 });
const paper = new THREE.MeshStandardMaterial({ color: 0xffd5a5, roughness: 0.92 });
const teal = new THREE.MeshStandardMaterial({ color: 0x68dcd4, emissive: 0x42c7b9, emissiveIntensity: 0.55 });
const amber = new THREE.MeshStandardMaterial({ color: 0xffb76b, emissive: 0xfb6a36, emissiveIntensity: 0.42 });

function block(parent, material, width, height, depth, x, y, z) {
  const mesh = new THREE.Mesh(new THREE.BoxGeometry(width, height, depth), material);
  mesh.position.set(x, y, z);
  parent.add(mesh);
  return mesh;
}

function nightTexture(loader) {
  const map = loader.load(NIGHT_ART);
  map.colorSpace = THREE.SRGBColorSpace;
  return map;
}

function room(root, loader) {
  // A lit window set into the room shell, with mullions and a sill.
  const windowView = new THREE.Mesh(new THREE.PlaneGeometry(2.37, 1.46),
    new THREE.MeshBasicMaterial({ map: nightTexture(loader), color: 0xc3b9dd, toneMapped: false }));
  windowView.position.set(-4.75, 2.15, -5.82);
  root.add(windowView);
  for (const x of [-5.98, -4.75, -3.52]) {
    block(root, metal, 0.07, 1.6, 0.07, x, 2.15, -5.75);
  }
  for (const y of [1.39, 2.11, 2.91]) {
    block(root, metal, 2.53, 0.07, 0.07, -4.75, y, -5.75);
  }
  block(root, panelMaterial, 2.62, 0.1, 0.2, -4.75, 1.34, -5.68);
  block(root, teal, 2.44, 0.025, 0.025, -4.75, 1.31, -5.57);

  const bookshelf = new THREE.Group();
  bookshelf.position.set(6.32, 0, -4.62);
  root.add(bookshelf);
  bookshelf.rotation.y = -Math.PI / 2;
  for (let shelf = 0; shelf < 3; shelf++) {
    const y = 0.32 + shelf * 0.42;
    block(bookshelf, panelMaterial, 1.16, 0.07, 0.28, 0, y, 0);
    for (let i = 0; i < 7; i++) {
      const height = 0.18 + ((i + shelf) % 4) * 0.035;
      const cover = [paper, panelMaterial, metal, teal][(i + shelf) % 4];
      block(bookshelf, cover, 0.095, height, 0.205, -0.47 + i * 0.142, y + height / 2, 0);
    }
  }

  block(root, panelMaterial, 0.44, 0.035, 0.28, 3.55, 0.775, -0.89);
  const pages = block(root, paper, 0.41, 0.022, 0.25, 3.55, 0.802, -0.89);
  pages.name = "study-book";
  block(root, panelMaterial, 0.48, 0.42, 0.5, 3.2, 0.21, -0.02);
  block(root, metal, 0.48, 0.43, 0.07, 3.2, 0.56, 0.21);
}

function skyline(root, loader) {
  const sky = new THREE.Mesh(new THREE.PlaneGeometry(78, 28),
    new THREE.MeshBasicMaterial({ map: nightTexture(loader), color: 0xafa0c5, toneMapped: false, fog: false }));
  sky.position.set(0, 8, -20);
  sky.name = "pumpkingrad-skyline";
  root.add(sky);
}

function street(root, loader) {
  skyline(root, loader);
  // Window frames, recesses and a clear entrance at the shop.
  for (let building = -2; building <= 2; building++) {
    for (let row = 0; row < 2; row++) {
      for (let i = 0; i < 3; i++) {
        const x = building * 5.5 - 1.28 + i * 1.27;
        const y = 1.65 + row * 1.3;
        const light = (building * 3 + i + row) % 3 === 0 ? teal : amber;
        block(root, metal, 0.78, 1.01, 0.1, x, y, -6.86);
        block(root, light, 0.66, 0.85, 0.02, x, y, -6.80);
        block(root, metal, 0.044, 0.85, 0.045, x, y, -6.77);
        block(root, metal, 0.88, 0.08, 0.24, x, y - 0.53, -6.76);
      }
    }
  }
  block(root, panelMaterial, 2.65, 0.18, 1.05, -5.8, 2.34, -5.32);
  block(root, teal, 2.65, 0.035, 0.035, -5.8, 2.21, -4.79);
  block(root, metal, 2.4, 0.1, 0.71, -5.8, 0.05, -5.1);
}

function city(root, loader) {
  skyline(root, loader);
  // Paper notices below a light so players can find the jobs panel in the world.
  for (const x of [4.67, 5.73]) block(root, metal, 0.075, 2.1, 0.075, x, 1.05, -3.25);
  block(root, panelMaterial, 1.31, 0.76, 0.16, 5.2, 1.55, -3.25);
  for (let index = 0; index < 3; index++) {
    const note = block(root, paper, 0.28, 0.45, 0.02, 4.81 + index * 0.37, 1.52, -3.15);
    note.rotation.z = (index - 1) * 0.12;
  }
  block(root, amber, 1.2, 0.04, 0.085, 5.2, 1.98, -3.16);
}

export function addCityDetails(location, root, loader) {
  if (location === "room") room(root, loader);
  else if (location === "street") street(root, loader);
  else if (location === "city") city(root, loader);
  else if (location === "roof" || location === "construction") skyline(root, loader);
}
