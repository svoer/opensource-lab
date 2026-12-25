import * as THREE from 'three';
import * as K from './kit.js';
const fireflies = [];
for (let i = 0; i < 500; i++) {
  fireflies.push({ p: [K.rand(-26, 26), 6 + K.rand(-18, 18), K.rand(-26, 26)], s: 0.05, c: 0xffd070, w: 0.01 });
}
K.particles({ count: 500, box: [26, 18, 26], center: [0, 6, 0], color: 0xffd070, size: 60, fall: -0.2, twinkle: 1, glow: 2 });

const leaves = [];
for (let i = 0; i < 160; i++) {
  leaves.push({ p: [K.rand(-16, 16), 2 + K.rand(-20, 20), K.rand(-16, 16)], s: 0.05, c: 0xd8e070, w: 0.012 });
}
K.particles({ count: 160, box: [16, 20, 16], center: [0, 2, 0], color: 0xd8e070, size: 70, fall: 0.7 });