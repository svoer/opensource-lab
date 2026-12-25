import * as THREE from 'three';
import * as K from './kit.js';

const stalks = [], ears = [];
for (let i = 0; i < 46000; i++) {
  const x = K.rand(-34, 34), z = K.rand(-52, 15), y = K.rand(1.0, 1.25), rx = K.rand(-0.15, 0.15), rz = K.rand(-0.15, 0.15);
  stalks.push({ p: [x, y / 2, z], s: [1, y, 1], r: [rx, 0, rz], c: K.pick([0x9a6a24, 0xd89a3a]), w: 0.05 });
  ears.push({ p: [x + Math.sin(-rz) * y / 2, y + 0.1, z + Math.sin(rx) * y / 2], r: [rx, 0, rz], c: K.pick([0xffc765, 0xf0b048, 0xffd98a, 0xe0983c]), w: 0.05 });
}
K.instances(new THREE.ConeGeometry(0.018, 1, 4), K.windMaterial({ emissive: 0x6a3a08, emissiveIntensity: 0.5 }), stalks, false);
K.instances(new THREE.SphereGeometry(0.05, 5, 5).scale(0.8, 3.4, 0.8), K.windMaterial({ emissive: 0xb06814, emissiveIntensity: 0.6 }), ears, false);