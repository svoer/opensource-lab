import * as THREE from 'three';
import * as K from './kit.js';

const cubes = [], S = 0.5, R = 9;
for (let x = -R - 2; x <= R + 2; x += S) for (let z = -R - 2; z <= R + 2; z += S) {
  const d = Math.hypot(x, z) + (K.noise2(x * 0.35 + 9, z * 0.35) - 0.5) * 4;
  if (d >= R) continue;
  const top = Math.round(K.noise2(x * 0.2, z * 0.2) * 3) * S - S;
  // grass layer at y ≈ 0.5
  if (top >= -1) cubes.push({ p: [x, top, z], c: K.pick([0x6fb84a, 0x82c858, 0x5fa540]) });
  // earth layers
  if (top >= -2) cubes.push({ p: [x, top - S, z], c: 0x8a5a38 });
  if (top >= -3) cubes.push({ p: [x, top - 2 * S, z], c: 0x8a5a38 });
  // rock layers
  if (top >= -4) cubes.push({ p: [x, top - 3 * S, z], c: K.pick([0x8a8290, 0x76707e, 0x9a90a0]) });
  if (top >= -5) cubes.push({ p: [x, top - 4 * S, z], c: K.pick([0x8a8290, 0x76707e, 0x9a90a0]) });
}
K.instances(new THREE.BoxGeometry(S, S, S), new THREE.MeshStandardMaterial({ roughness: 0.9 }), cubes);

// 700 flowers on grass, radius 7.5
const flowers = [];
for (let i = 0; i < 700; i++) {
  const a = K.rand(0, 6.283), r = K.rand(0.5, 7.5);
  const d = Math.hypot(r, 0);
  if (d <= 7.5) {
    const x = Math.cos(a) * r, z = Math.sin(a) * r;
    const grassY = Math.round(K.noise2(x * 0.2, z * 0.2) * 3) * S - S;
    flowers.push({ p: [x, grassY, z], s: K.rand(0.12, 0.2), c: K.pick([0xffffff, 0xffd84a, 0xff8ab8]), w: 0.02 });
  }
}
K.instances(new THREE.SphereGeometry(0.08, 6, 6), new THREE.MeshStandardMaterial({ roughness: 0.8 }), flowers, false);
