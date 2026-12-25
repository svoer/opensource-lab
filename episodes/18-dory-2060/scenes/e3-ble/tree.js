import * as THREE from 'three';
import * as K from './kit.js';

const trunk = K.mesh(new THREE.CylinderGeometry(0.25, 0.45, 6, 8), 0x2e2410, 11, 3, -34);
trunk.rotation.y = Math.PI / 2;

const crown = [];
for (let i = 0; i < 2200; i++) {
  const a = K.rand(0, 6.283), v = Math.acos(K.rand(-0.2, 1)), q = Math.cbrt(K.rand(0.4, 1));
  crown.push({ p: [Math.sin(v) * Math.cos(a) * 3 + 11, 7 + Math.cos(v) * 2.2 * q - 1.6, Math.sin(v) * Math.sin(a) * 3 - 34], s: K.rand(0.25, 0.45), c: K.pick([0x2e2410, 0x453414, 0x5a4418]), w: 0.04 });
}
K.instances(new THREE.BoxGeometry(1, 1, 1), K.windMaterial(), crown);
