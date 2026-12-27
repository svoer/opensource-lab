import * as THREE from 'three';
import * as K from './kit.js';

K.start({
  path: (a, t) => ({
    from: [Math.sin(a) * 9, 5 + Math.sin(a * 2) * 2, 30 - 5 * Math.cos(a)],
    to: [Math.sin(t * 0.35 - 0.4) * 6, 4.5, 0]
  }),
  loop: 40,
  exposure: 1.0,
  bloom: 0.7,
  threshold: 0.6
});
