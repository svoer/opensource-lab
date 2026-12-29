import * as THREE from 'three';
import * as K from './kit.js';

const lanterns = [];
const plates = [];
for (let i = 0; i < 110; i++) {
  const x = K.rand(-45, 45), z = K.rand(-38, 28);
  const avoid = Math.abs(x) < 5 && z > 10;
  let xFinal = x;
  if (avoid) {
    const dir = x > 0 ? 1 : -1;
    xFinal = x + dir * (K.rand(5, 15));
  }
  lanterns.push({ p: [xFinal, 0.4, z], r: [K.rand(0.1, 0.4), K.rand(0.1, 0.4), 0], c: K.pick([0xffb050, 0xff7a50, 0xffd890, 0xff9ab0]) });
  plates.push({ p: [xFinal, 0.05, z], c: 0x3a2418 });
}
K.instances(new THREE.BoxGeometry(0.7, 0.7, 0.7), new THREE.MeshBasicMaterial({ color: new THREE.Color(2.4, 1.9, 1.6) }), lanterns);
K.instances(new THREE.BoxGeometry(1, 0.1, 1), new THREE.MeshStandardMaterial({ color: new THREE.Color(0.24, 0.15, 0.11) }), plates);
