import * as THREE from 'three';
import * as K from './kit.js';

for (let i = 0; i < 100; i++) {
  const h = K.rand(0.03, 0.88), a = K.rand(0, 6.283), r = 3.4 * (1 - h * 0.88) + 0.12;
  const s = K.rand(0.14, 0.25), c = K.pick([0xc01020, 0xe0a020, 0xd8e0f0, 0x1840b0]);
  K.mesh(new THREE.SphereGeometry(s, 24, 16), K.shiny(c), Math.cos(a) * r, 0.8 + h * 7.6, Math.sin(a) * r);
}
