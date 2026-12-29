import * as THREE from 'three';
import * as K from './kit.js';

// Island structure (Voxel island recipe modified)
const cubes = [], S = 0.5, R = 9;
for (let x = -R - 2; x <= R + 2; x += S) for (let z = -R - 2; z <= R + 2; z += S) {
  const d = Math.hypot(x, z) + (K.noise2(x * 0.35 + 9, z * 0.35) - 0.5) * 4;
  if (d >= R) continue;
  // Depth is 9 in the middle (d=0) and decreases towards the edge
  const depth = 9 * Math.pow(1 - d / R, 0.7) + K.noise2(x, z) * 1.5;
  const top = Math.round(K.noise2(x * 0.2, z * 0.2) * 3) * S - S;
  for (let k = 0; k * S <= depth; k++) {
    let color;
    if (k === 0) { // Grass
      color = K.pick([0x6fb84a, 0x82c858, 0x5fa540]);
    } else if (k <= 1) { // Earth (2 layers)
      color = 0x8a5a38;
    } else { // Rock
      color = K.pick([0x8a8290, 0x76707e, 0x9a90a0]);
    }
    cubes.push({ p: [x, top - k * S, z], c: color });
  }
}
K.instances(new THREE.BoxGeometry(S, S, S), new THREE.MeshStandardMaterial({ roughness: 0.9 }), cubes);

// Flowers on the grass
const petals = [];
const flower_count = 700;
for (let i = 0; i < flower_count; i++) {
  const a = K.rand(0, 6.283), r = K.rand(0, 7.5);
  const x = Math.cos(a) * r, z = Math.sin(a) * r;
  const d = Math.hypot(x, z);
  if (d <= 7.5) {
    // Use height formula similar to grass
    const y_base = K.noise2(x * 0.2, z * 0.2) * 3 * 0.5 - 0.15;
    petals.push({ p: [x, y_base, z], s: K.rand(0.12, 0.2), c: K.pick([0xffd84a, 0xff8ab8, 0xffffff]), w: 0.02 });
  }
}
K.instances(new THREE.BoxGeometry(1, 1, 1), K.windMaterial(), petals);