import * as THREE from 'three';
import * as K from './kit.js';

K.start({
  path: (a, t) => ({ from: [Math.sin(a) * 8, 7 + Math.sin(a) * 3, 44 + Math.cos(a) * 4], to: [Math.sin(a) * 4, 15 + Math.sin(a) * 2, -30] }),
  loop: 40,
  exposure: 1.05,
  bloom: 0.7,
  threshold: 0.65
});
