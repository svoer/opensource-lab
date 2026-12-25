import * as THREE from 'three';
import * as K from './kit.js';

const poppies = [];
for (let i = 0; i < 450; i++) {
  const x = K.rand(-16, 16), z = K.rand(-14, 11), y = 1.2;
  poppies.push({ p: [x, y, z], s: [0.1, 0.06, 0.1], c: K.pick([0xd82818, 0xf04028, 0xb81c14]), w: 0.05 });
}
K.instances(new THREE.SphereGeometry(1, 8, 6), K.windMaterial({ emissive: 0x801408, emissiveIntensity: 0.6 }), poppies);