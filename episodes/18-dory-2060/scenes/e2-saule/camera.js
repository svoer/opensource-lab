import * as THREE from 'three';
import * as K from './kit.js';

K.start({
  path: (a, t) => ({ from: [Math.sin(a) * 15, 4 + Math.cos(a) * 2.5, 31 + Math.cos(a * 2) * 2], to: [0, 1.2, 0] }),
  loop: 40,
  exposure: 0.9,
  bloom: 0.28,
  sun: new THREE.Vector3(0, 5, -40),
  rays: 1.4
});