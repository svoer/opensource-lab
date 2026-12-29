import * as THREE from 'three';
import * as K from './kit.js';

// Light snow particles
K.particles({
  count: 1600,
  box: [70, 34, 60],
  center: [0, 15, 0],
  color: 0xe8f4ff,
  size: 46,
  fall: 0.7,
  twinkle: 0.3
});