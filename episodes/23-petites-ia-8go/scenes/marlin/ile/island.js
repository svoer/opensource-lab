import * as THREE from 'three';
import * as K from './kit.js';

const cubes = [], S = 0.5, R = 9;
for (let x = -R - 2; x <= R + 2; x += S) for (let z = -R - 2; z <= R + 2; z += S) {
  const d = Math.hypot(x, z) + (K.noise2(x * 0.35 + 9, z * 0.35) - 0.5) * 4;
  if (d >= R) continue;
  const top = Math.round(K.noise2(x * 0.2, z * 0.2) * 3) * S - S;
  const depth = 6 * Math.pow(1 - d / R, 0.7) + K.noise2(x, z) * 1.5;
  for (let k = 0; k * S <= depth; k++) {
    cubes.push({ p: [x, top - k * S, z], c: k === 0 ? K.pick([0x6fb84a, 0x82c858, 0x5fa540]) : k < 3 ? K.pick([0x8a5a38]) : K.pick([0x8a8290, 0x76707e, 0x9a90a0]) });
  }
}
K.instances(new THREE.BoxGeometry(S, S, S), new THREE.MeshStandardMaterial({ roughness: 0.9 }), cubes);

const flowers = [];
for (let i = 0; i < 700; i++) {
  const a = K.rand(0, 6.283), r = K.rand(1, 7.5);
  const x = Math.cos(a) * r, z = Math.sin(a) * r;
  const h = Math.round(K.noise2(x * 0.2, z * 0.2) * 3) * S - S;
  flowers.push({ p: [x, h, z], s: K.rand(0.12, 0.2), c: K.pick([0xffffff, 0xffd84a, 0xff8ab8]), w: 0.02 });
}
K.instances(new THREE.BoxGeometry(1, 1, 1), new THREE.MeshStandardMaterial({ roughness: 0.95 }), flowers);
