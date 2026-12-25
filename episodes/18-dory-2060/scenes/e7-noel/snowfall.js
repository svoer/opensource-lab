import * as THREE from 'three';
import * as K from './kit.js';

K.particles({ count: 2600, box: [44, 26, 44], center: [0, 11, 0], size: 70, fall: 1.2 });
K.particles({ count: 700, box: [11, 11, 11], center: [0, 5, 0], color: 0xffd070, size: 45, fall: 0.1, twinkle: 1, glow: 3 });
K.bokeh(0xffb060, 16, 0.12);