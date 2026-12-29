import * as THREE from 'three';
import * as K from './kit.js';

// Island 1: [-19, 5, -16]
let islets = [];
for (let x = -19 - 2; x <= 19 + 2; x += 0.5) for (let z = -19 - 2; z <= 19 + 2; z += 0.5) {
  const d = Math.hypot(x, z) + (K.noise2(x * 0.35 + 9, z * 0.35) - 0.5) * 4;
  if (d >= 19) continue;
  const top = Math.round(K.noise2(x * 0.2, z * 0.2) * 3) * 0.5 - 0.5, depth = 3 * Math.pow(1 - d / 19, 0.7) + K.noise2(x, z) * 1.5;
  for (let k = 0; k * 0.5 <= depth; k++) {
    const c = k === 0 ? K.pick([0x5f9a40, 0x6aa648]) : k < 2 ? 0x7a5636 : K.pick([0x707078, 0x808088]);
    islets.push({ p: [x, top - k * 0.5, z], c });
  }
}
K.instances(new THREE.BoxGeometry(0.5, 0.5, 0.5), new THREE.MeshStandardMaterial({ roughness: 0.9 }), islets);

// Tree 1 on island 1
const trunk1 = [], crown1 = [];
for (let y = 0; y < 1.4; y += 0.1) {
  const w = 0.35 - y * 0.15;
  for (let i = 0; i < 14; i++) trunk1.push({ p: [Math.sin(y * 0.4) * 0.6 + K.rand(-w, w) / 2, y, Math.cos(y * 0.4) * 0.6 + K.rand(-w, w) / 2], c: 0x5a4030 });
}
for (let i = 0; i < 260; i++) {
  const d = new THREE.Vector3().randomDirection().multiplyScalar(1.2 * Math.cbrt(K.rand(0.3, 1)));
  crown1.push({ p: [Math.cos(i * 0.05) * 1.2, 1.4 + d.y * 0.8, Math.sin(i * 0.05) * 1.2], s: 0.3, c: 0xffb8d4, w: 0.03 });
}
K.instances(new THREE.BoxGeometry(0.34, 0.34, 0.34), new THREE.MeshStandardMaterial({ roughness: 0.95 }), trunk1);
K.instances(new THREE.BoxGeometry(1, 1, 1), K.windMaterial({ emissive: 0x303030, emissiveIntensity: 0.45 }), crown1, false);

// Island 2: [18, 8, -20]
islets = [];
for (let x = -18 - 2; x <= 18 + 2; x += 0.5) for (let z = -18 - 2; z <= 18 + 2; z += 0.5) {
  const d = Math.hypot(x, z) + (K.noise2(x * 0.35 + 9, z * 0.35) - 0.5) * 4;
  if (d >= 18) continue;
  const top = Math.round(K.noise2(x * 0.2, z * 0.2) * 3) * 0.5 - 0.5, depth = 3 * Math.pow(1 - d / 18, 0.7) + K.noise2(x, z) * 1.5;
  for (let k = 0; k * 0.5 <= depth; k++) {
    const c = k === 0 ? K.pick([0x5f9a40, 0x6aa648]) : k < 2 ? 0x7a5636 : K.pick([0x707078, 0x808088]);
    islets.push({ p: [x, top - k * 0.5, z], c });
  }
}
K.instances(new THREE.BoxGeometry(0.5, 0.5, 0.5), new THREE.MeshStandardMaterial({ roughness: 0.9 }), islets);

// Tree 2 on island 2
const trunk2 = [], crown2 = [];
for (let y = 0; y < 1.4; y += 0.1) {
  const w = 0.35 - y * 0.15;
  for (let i = 0; i < 14; i++) trunk2.push({ p: [Math.sin(y * 0.4) * 0.6 + K.rand(-w, w) / 2, y, Math.cos(y * 0.4) * 0.6 + K.rand(-w, w) / 2], c: 0x5a4030 });
}
for (let i = 0; i < 260; i++) {
  const d = new THREE.Vector3().randomDirection().multiplyScalar(1.2 * Math.cbrt(K.rand(0.3, 1)));
  crown2.push({ p: [Math.cos(i * 0.05) * 1.2, 1.4 + d.y * 0.8, Math.sin(i * 0.05) * 1.2], s: 0.3, c: 0xffb8d4, w: 0.03 });
}
K.instances(new THREE.BoxGeometry(0.34, 0.34, 0.34), new THREE.MeshStandardMaterial({ roughness: 0.95 }), trunk2);
K.instances(new THREE.BoxGeometry(1, 1, 1), K.windMaterial({ emissive: 0x303030, emissiveIntensity: 0.45 }), crown2, false);

// Island 3: [-10, 12, -30]
islets = [];
for (let x = -10 - 2; x <= 10 + 2; x += 0.5) for (let z = -10 - 2; z <= 10 + 2; z += 0.5) {
  const d = Math.hypot(x, z) + (K.noise2(x * 0.35 + 9, z * 0.35) - 0.5) * 4;
  if (d >= 10) continue;
  const top = Math.round(K.noise2(x * 0.2, z * 0.2) * 3) * 0.5 - 0.5, depth = 3 * Math.pow(1 - d / 10, 0.7) + K.noise2(x, z) * 1.5;
  for (let k = 0; k * 0.5 <= depth; k++) {
    const c = k === 0 ? K.pick([0x5f9a40, 0x6aa648]) : k < 2 ? 0x7a5636 : K.pick([0x707078, 0x808088]);
    islets.push({ p: [x, top - k * 0.5, z], c });
  }
}
K.instances(new THREE.BoxGeometry(0.5, 0.5, 0.5), new THREE.MeshStandardMaterial({ roughness: 0.9 }), islets);

// Tree 3 on island 3
const trunk3 = [], crown3 = [];
for (let y = 0; y < 1.4; y += 0.1) {
  const w = 0.35 - y * 0.15;
  for (let i = 0; i < 14; i++) trunk3.push({ p: [Math.sin(y * 0.4) * 0.6 + K.rand(-w, w) / 2, y, Math.cos(y * 0.4) * 0.6 + K.rand(-w, w) / 2], c: 0x5a4030 });
}
for (let i = 0; i < 260; i++) {
  const d = new THREE.Vector3().randomDirection().multiplyScalar(1.2 * Math.cbrt(K.rand(0.3, 1)));
  crown3.push({ p: [Math.cos(i * 0.05) * 1.2, 1.4 + d.y * 0.8, Math.sin(i * 0.05) * 1.2], s: 0.3, c: 0xffb8d4, w: 0.03 });
}
K.instances(new THREE.BoxGeometry(0.34, 0.34, 0.34), new THREE.MeshStandardMaterial({ roughness: 0.95 }), trunk3);
K.instances(new THREE.BoxGeometry(1, 1, 1), K.windMaterial({ emissive: 0x303030, emissiveIntensity: 0.45 }), crown3, false);
