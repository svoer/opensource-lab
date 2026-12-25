import * as THREE from 'three';
import * as K from './kit.js';
const puffs = [];
for (let i = 0; i < 1000; i++) {
  const s = K.rand(2.5, 7);
  puffs.push({ p: [K.rand(-90, 90), K.rand(-26, -21), K.rand(-90, 40)], s: [s, s * 0.45, s], c: K.pick([0xffe4dc, 0xffd0c8, 0xf4c0d8]) });
}
K.instances(new THREE.SphereGeometry(1, 12, 10), new THREE.MeshStandardMaterial({ roughness: 1, emissive: 0x6a4a50 }), puffs, false);

const islands = [];
for (const [x, y, z] of [[-17, 6, -16], [18, 8, -20], [-13, -3, -22]]) {
  for (let i = 0; i < 200; i++) {
    const h = K.rand(0, 1.2);
    islands.push({ p: [x + K.rand(-1.2, 1.2), y - h * 0.5, z + K.rand(-1.2, 1.2)], s: [0.5, 0.5, 0.5], c: h < 0.5 ? 0x5f9a40 : 0x808088 });
  }
}
K.instances(new THREE.BoxGeometry(0.5, 0.5, 0.5), new THREE.MeshStandardMaterial({ roughness: 0.9 }), islands);