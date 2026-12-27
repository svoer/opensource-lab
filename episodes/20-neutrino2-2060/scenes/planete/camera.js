import * as THREE from 'three';
import * as K from './kit.js';

K.start({
  path: (a, t) => ({ from: [Math.sin(a) * 30, 7 + Math.sin(a * 2) * 5, Math.cos(a) * 30], to: [0, 0, 0] }),
  loop: 50, exposure: 1.0, bloom: 0.4, threshold: 0.85
});
