import * as THREE from 'three';
import * as K from './kit.js';

const wood = [];
const trunkColor = 0x5a3828, branchColor = 0x6a4632;

// Main trunk: leaning curve, 6 units high
for (let y = 0; y <= 6; y += 0.25) {
  const x = Math.sin(y * 0.4) * 0.6;
  const w = 1.2 - y * 0.12;
  for (let i = 0; i < Math.floor(w * 14); i++) {
    wood.push({ p: [x + K.rand(-w / 2, w / 2), 0.5 + y, K.rand(-w / 2, w / 2)], c: trunkColor });
  }
}

// 8 branches growing from the trunk
for (let b = 0; b < 8; b++) {
  const angle = b / 8 * 6.283;
  const branchLen = 4;
  for (let t = 0; t <= 1; t += 0.08) {
    const bx = Math.cos(angle) * t * branchLen;
    const by = 0.5 + Math.sin(t * 2.6) * 1.8;
    const bz = Math.sin(angle) * t * branchLen;
    const w = 0.45 - t * 0.25;
    for (let i = 0; i < Math.floor(w * 14); i++) {
      wood.push({ p: [bx + K.rand(-w / 2, w / 2), by + K.rand(-0.15, 0.15), bz + K.rand(-w / 2, w / 2)], c: branchColor });
    }
  }
}

K.instances(new THREE.BoxGeometry(0.34, 0.34, 0.34), new THREE.MeshStandardMaterial({ roughness: 0.95 }), wood);
