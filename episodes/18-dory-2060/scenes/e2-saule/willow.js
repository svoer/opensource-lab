import * as THREE from 'three';
import * as K from './kit.js';
const leaves = [], RD = 7, TOP = 11.5;
for (let b = 0; b < 64; b++) {
  const ba = b * 2.4, br = RD * Math.sqrt((b + 0.5) / 64), long = K.rand(0.75, 1.2);
  if (Math.sin(ba) > 0.8 && br > 2.5) continue;
  for (let k = 0; k < 20; k++) {
    const x = Math.cos(ba) * br + K.rand(-0.75, 0.75), z = Math.sin(ba) * br + K.rand(-0.75, 0.75), r = Math.hypot(x, z), y0 = TOP - r * r * 0.13 + K.rand(-0.3, 0.3);
    const n = Math.floor((15 + (r / RD) * 24) * long * K.rand(0.7, 1.1));
    for (let i = 0; i < n; i++) leaves.push({ p: [x + K.rand(-0.05, 0.05), y0 - i * 0.3, z + K.rand(-0.05, 0.05)], s: [0.14, 0.34, 0.14], c: i > n * 0.7 ? 0xf0dc68 : K.pick([0x5cb040, 0x78c850, 0x94d860]), w: 0.011 * i });
  }
}
K.instances(new THREE.BoxGeometry(1, 1, 1), K.windMaterial({ emissive: 0x3a5a14, emissiveIntensity: 0.7 }), leaves);