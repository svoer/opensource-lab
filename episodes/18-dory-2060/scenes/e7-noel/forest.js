import * as THREE from 'three';
import * as K from './kit.js';

const cones = [];
for (let i = 0; i < 90; i++) {
  const a = K.rand(3.3, 6.1), r = K.rand(18, 34), x = Math.cos(a) * r, z = Math.sin(a) * r, H = K.rand(5, 10);
  for (let k = 0; k < 3; k++) cones.push({ p: [x, H * (0.22 + k * 0.25), z], s: [H * (0.24 - k * 0.055), H * 0.45, H * (0.24 - k * 0.055)], c: K.pick([0x14304a, 0x1c4650, 0x24505c]) });
}
const top = [];
for (let i = 0; i < 90; i++) {
  const a = K.rand(3.3, 6.1), r = K.rand(18, 34), x = Math.cos(a) * r, z = Math.sin(a) * r, H = K.rand(5, 10);
  const k = 2;
  const c = K.pick([0x14304a, 0x1c4650, 0x24505c, 0x8fb0d8]);
  top.push({ p: [x, H * (0.22 + k * 0.25), z], s: [H * (0.24 - k * 0.055), H * 0.45, H * (0.24 - k * 0.055)], c });
}
K.instances(new THREE.ConeGeometry(1, 1, 9), new THREE.MeshStandardMaterial({ roughness: 1 }), cones);
K.instances(new THREE.ConeGeometry(1, 1, 9), new THREE.MeshStandardMaterial({ roughness: 1 }), top);