import * as THREE from 'three';
import * as K from './kit.js';

K.start({
  path: (a, t) => ({ from: [Math.sin(a) * 3, 1.75 + Math.sin(a * 2) * 0.25, 13 + Math.cos(a) * 3], to: [Math.sin(a) * 1.5, 2.3, -30] }),
  loop: 40,
  exposure: 1.0,
  bloom: 0.5,
  sun: new THREE.Vector3(0, 4, -40),
  rays: 2
});