import * as THREE from 'three';
import * as K from './kit.js';

K.start({
  path: (a, t) => ({
    from: [Math.sin(a) * (17 + 5 * Math.cos(a)), 2.6 + 2.2 * Math.sin(a), Math.cos(a) * (17 + 5 * Math.cos(a))],
    to: [0, 0, 0]
  }),
  loop: 45,
  exposure: 1.0,
  bloom: 0.25,
  threshold: 0.85
});
