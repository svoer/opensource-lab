import * as THREE from 'three';
import * as K from './kit.js';

K.bokeh(0xffb860, 30, 0.3);
K.particles({ count: 900, box: [36, 7, 34], center: [0, 3, 0], color: 0xffc060, size: 38, fall: -0.15, twinkle: 1, glow: 2 });
