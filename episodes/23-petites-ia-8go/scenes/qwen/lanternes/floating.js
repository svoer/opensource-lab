import * as THREE from 'three';
import * as K from './kit.js';

const lanterns = [], plates = [];
for (let i = 0; i < 110; i++) {
  const x = K.rand(-45, 45), z = K.rand(-38, 28);
  if (Math.abs(x) < 5 && z > 10) continue;
  lanterns.push({ p: [x, 0.4, z], s: [0.7, 0.7, 0.7], r: [K.rand(-0.3, 0.3), K.rand(-0.3, 0.3), 0], c: K.pick([0xffb050, 0xff7a50, 0xffd890, 0xff9ab0]), w: 0.02 });
  plates.push({ p: [x, 0.05, z], s: [1, 0.1, 1], c: 0x3a2418, w: 0.02 });
}
K.instances(new THREE.BoxGeometry(0.7, 0.7, 0.7), new THREE.MeshBasicMaterial({ color: new THREE.Color(2.4, 1.9, 1.6) }), lanterns);
K.instances(new THREE.BoxGeometry(1, 0.1, 1), new THREE.MeshStandardMaterial({ color: 0x3a2418 }), plates);
