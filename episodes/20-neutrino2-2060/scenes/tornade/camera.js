import * as THREE from 'three';
import * as K from './kit.js';

K.start({
  path: (a, t) => ({
    from: [Math.sin(a) * 7 + Math.sin(t * 9) * 0.03, 2.3 + Math.sin(a * 2) * 0.5 + Math.sin(t * 11) * 0.03, 26],
    to: [0, 8.5, 0]
  }),
  loop: 40,
  exposure: 0.62,
  bloom: 0.3,
  threshold: 0.8
});
