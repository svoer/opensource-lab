import * as THREE from 'three';
import * as K from './kit.js';
const H = 7.6, R = 3.4, LAYERS = 8, NEEDLES = 3000, needles = [];
for (let i = 0; i < LAYERS; i++) {
  const h = i / LAYERS, yTop = 0.8 + (h + 1.35 / LAYERS) * H, rMax = R * (1 - h * 0.88);
  for (let j = 0; j < NEEDLES; j++) {
    const a = K.rand(0, 6.283), k = Math.sqrt(K.rand(0.02, 1)), r = k * rMax;
    needles.push({ p: [Math.cos(a) * r, yTop - k * (H / LAYERS) * 1.5 + K.rand(-0.08, 0.08), Math.sin(a) * r], s: [1, K.rand(0.7, 1.3), 1], r: [1.9 * Math.sin(a), 0, -1.9 * Math.cos(a)], c: k > 0.8 && Math.random() < 0.3 ? 0xeaf4ff : k > 0.6 ? K.pick([0x1f6b38, 0x2f8a4a]) : 0x0f3d22 });
  }
}
K.instances(new THREE.ConeGeometry(0.045, 0.6, 4), new THREE.MeshStandardMaterial({ roughness: 0.8 }), needles);
const trunk = new THREE.CylinderGeometry(0.2, 0.3, 1.6, 12);
K.mesh(trunk, 0x4a3020, 0, 0.6, 0);