import * as THREE from 'three';
import * as K from './kit.js';

const snow = [];
for (let x = -36; x <= 36; x += 0.6) for (let z = -36; z <= 36; z += 0.6) {
  const d = Math.hypot(x, z);
  const y = K.noise2(x * 0.12, z * 0.12) * Math.min(3, d * 0.09) - 0.45;
  snow.push({ p: [x, y, z], s: [1, 1, 1], c: K.pick([0xffffff, 0xfafcff, 0xf4f8ff]) });
}
K.instances(new THREE.BoxGeometry(0.6, 0.6, 0.6), new THREE.MeshStandardMaterial({ roughness: 0.9 }), snow);