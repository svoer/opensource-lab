import * as THREE from 'three';
import * as K from './kit.js';

K.start({
  path: (a, t) => ({ 
    from: [Math.sin(a) * 9, 4 + Math.sin(a * 2) * 1.2, 30 + Math.cos(a) * 4], 
    to: [Math.sin(a) * 5, 15, -50] 
  }),
  loop: 40, 
  exposure: 1.1, 
  bloom: 0.55, 
  threshold: 0.6
});