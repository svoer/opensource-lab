import * as THREE from 'three';
import * as K from './kit.js';

const R = 9;
const cubes = [];
for (let x = -R - 2; x <= R + 2; x += 0.5) for (let z = -R - 2; z <= R + 2; z += 0.5) {
  const d = Math.hypot(x, z) + (K.noise2(x * 0.35 + 9, z * 0.35) - 0.5) * 4;
  if (d >= R) continue;
  const top = Math.round(K.noise2(x * 0.2, z * 0.2) * 3) * 0.5 - 0.5, depth = 8 * Math.pow(1 - d / R, 0.7) + K.noise2(x, z) * 1.5;
  for (let k = 0; k * 0.5 <= depth; k++) cubes.push({ p: [x, top - k * 0.5, z], c: k === 0 ? K.pick([0x6cc04a, 0x7fd257, 0x5aa83e, 0x92dc66]) : k < 3 ? 0x9a6438 : k < 5 ? 0x83522c : K.pick([0x8c84a0, 0x7a7490, 0x9d94ac, 0x6c6884, 0xa89cb0]) });
}
K.instances(new THREE.BoxGeometry(0.5, 0.5, 0.5), new THREE.MeshStandardMaterial({ roughness: 0.9 }), cubes);
