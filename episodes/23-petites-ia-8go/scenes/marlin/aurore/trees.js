import * as THREE from 'three';
import * as K from './kit.js';

const trees = [];
for (let i = 0; i < 170; i++) {
  const side = i < 85 ? 1 : -1;
  const x = side * K.rand(16, 75);
  const z = K.rand(-62, -12);
  const H = K.rand(4, 10);
  for (let k = 0; k < 3; k++) {
    trees.push({ p: [x, H * (0.22 + k * 0.25), z], s: [H * (0.24 - k * 0.055), H * 0.45, H * (0.24 - k * 0.055)], c: K.pick([0x16382e, 0x1d4a3a]) });
  }
  trees.push({ p: [x, H * 1.32 + K.rand(0.12, 0.24), z], s: [H * 0.17, H * 0.3, H * 0.17], c: 0xd8e8f5 });
}
K.instances(new THREE.ConeGeometry(1, 1, 9), new THREE.MeshStandardMaterial({ roughness: 1 }), trees);
K.mesh(new THREE.SphereGeometry(1, 48, 24), new THREE.MeshStandardMaterial({ color: 0xc8d8e8, roughness: 1 }), [-49, -0.6, -38]);
K.mesh(new THREE.SphereGeometry(1, 48, 24), new THREE.MeshStandardMaterial({ color: 0xc8d8e8, roughness: 1 }), [49, -0.6, -38]);
