import * as THREE from 'three';
import * as K from './kit.js';

K.particles({
  count: 900,
  box: [30, 20, 30],
  center: [0, 5, 0],
  color: 0xffb8d4,
  size: 70,
  fall: 0.9,
  twinkle: 0.2
});
