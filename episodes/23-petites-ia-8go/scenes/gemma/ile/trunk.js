import * as THREE from 'three';
import * as K from './kit.js';

const wood = [];
const block = (x, y, z, w) => {
  for (let i = 0; i < w * 14; i++) {
    wood.push({
      p: [x + K.rand(-w, w) / 2, y + K.rand(-0.15, 0.15), z + K.rand(-w, w) / 2],
      c: K.pick([0x5a3828, 0x6a4632]),
    });
  }
};

// Trunk (starting at y=0.5, height 6 units)
for (let y = 0; y <= 6; y += 0.25) {
  block(Math.sin(y * 0.4) * 0.6, y + 0.5, 0, 1.2 - y * 0.12);
}

// Branches (8 branches, 4 units long)
for (let b = 0; b < 8; b++) {
  const a = b / 8 * 6.283;
  for (let t = 0; t <= 1; t += 0.08) {
    block(0.5 + Math.cos(a) * t * 3.5, 0.5 + 6 + Math.sin(t * 2.6) * 1.8, Math.sin(a) * t * 3.5, 0.45 - t * 0.25);
  }
}

// Apply offset to the entire structure
const finalWood = wood.map(item => ({
  ...item,
  p: [item.p[0] - 1.5, item.p[1], item.p[2] - 1.5],
}));

K.instances(new THREE.BoxGeometry(0.34, 0.34, 0.34), new THREE.MeshStandardMaterial({ roughness: 0.95 }), finalWood);