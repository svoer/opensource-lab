import * as THREE from 'three';
import * as K from './kit.js';

const BALLS = 9, CENTER = [-1.2, 9, 0], PALE = [0xffd6e6, 0xffb4d2, 0xff9cc6], STRONG = 0xf06ea8;
const crown = [];
for (let b = 0; b < BALLS; b++) {
  const t = b * 2.4, R = b ? K.rand(1.9, 2.6) : 3.2, bx = CENTER[0] + (b ? Math.cos(t) * 3.4 : 0), by = CENTER[1] - (b ? K.rand(0.4, 1.8) : 0), bz = CENTER[2] + (b ? Math.sin(t) * 3.4 : 0);
  for (let i = 0; i < 1500; i++) {
    const d = new THREE.Vector3().randomDirection().multiplyScalar(R * Math.cbrt(K.rand(0.3, 1)));
    crown.push({ p: [bx + d.x, by + d.y * 0.8, bz + d.z], s: K.rand(0.2, 0.38), r: [K.rand(0, 3), K.rand(0, 3), 0], c: Math.random() < 0.2 ? STRONG : K.pick(PALE), w: 0.05 });
  }
}
K.instances(new THREE.BoxGeometry(1, 1, 1), K.windMaterial({ emissive: 0xb84a80, emissiveIntensity: 0.45 }), crown, false);
