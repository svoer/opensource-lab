import * as THREE from 'three';
import * as K from './kit.js';

K.start({
  path: (a, t) => ({ 
    from: [Math.sin(a) * 30, 8 + Math.sin(a * 2) * 4, Math.cos(a) * 30], 
    to: [0, 2.5, 0] 
  }),
  loop: 40, 
  exposure: 1.05, 
  bloom: 0.4, 
  threshold: 0.85
});