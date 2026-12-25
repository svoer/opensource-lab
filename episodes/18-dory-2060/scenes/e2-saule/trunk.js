import * as THREE from 'three';
import * as K from './kit.js';
const wood = [];
const block = (x, y, z, w) => {
  for (let i = 0; i < w * 14; i++) {
    wood.push({ p: [x + K.rand(-w, w) / 2, y + K.rand(-0.15, 0.15), z + K.rand(-w, w) / 2], c: K.pick([0x7a5236, 0x8a6040, 0x684428]) });
  }
};
for (let y = 0; y <= 7; y += 0.25) {
  block(Math.sin(y * 0.4) * 0.9, y, 0, 1.9 - y * 0.12);
}
for (let b = 0; b < 9; b++) {
  const a = b / 9 * 6.283;
  for (let t = 0; t <= 1; t += 0.08) {
    block(0.5 + Math.cos(a) * t * 3.5, 7 + Math.sin(t * 2.6) * 1.8, Math.sin(a) * t * 3.5, 0.45 - t * 0.25);
  }
}
for (let r = 0; r < 6; r++) {
  const a = K.rand(0, 6.283), r0 = K.rand(0.5, 2.0);
  for (let i = 0; i < 14; i++) {
    wood.push({ p: [Math.cos(a) * r0 + K.rand(-0.5, 0.5), 0.2 + K.rand(-0.15, 0.15), Math.sin(a) * r0 + K.rand(-0.5, 0.5)], c: K.pick([0x5a4030, 0x68493a]) });
  }
}
K.instances(new THREE.BoxGeometry(0.34, 0.34, 0.34), new THREE.MeshStandardMaterial({ roughness: 0.95 }), wood);