import * as THREE from 'three';
import * as K from './kit.js';

const petals = [];
for (let i = 0; i < 900; i++) {
  const a = K.rand(0, 6.283), r = 10 * Math.sqrt(K.rand(0.05, 1));
  petals.push({ p: [Math.cos(a) * r, K.rand(0.1, 1.5), Math.sin(a) * r], s: K.rand(0.15, 0.35), c: K.pick([0xffb8d4, 0xffc8e8]), w: 0.08 });
}
K.particles({ count: 900, box: [30, 20, 30], center: [0, 5, 0], color: 0xffb8d4, size: 70, fall: 0.9, twinkle: 0.2 });
