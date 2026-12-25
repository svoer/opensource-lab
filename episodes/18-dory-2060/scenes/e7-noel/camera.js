import * as THREE from 'three';
import * as K from './kit.js';

K.start({
  path: (a, t) => ({ from: [Math.sin(a) * 9, 4.5 + Math.sin(a * 2) * 2.2, 16 + Math.cos(a) * 3.5], to: [0, 4.2, 0] }),
  loop: 40,
  exposure: 1.05,
  bloom: 0.55,
  threshold: 0.8
});
