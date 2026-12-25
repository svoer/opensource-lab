import * as THREE from 'three';
import * as K from './kit.js';

const bulbs = [];
for (let i = 0; i < 340; i++) {
  const h = i / 340, a = h * 9 * 6.283, r = 3.4 * (1 - h * 0.88) + 0.12;
  bulbs.push({ p: [Math.cos(a) * r, 0.8 + h * 7.6, Math.sin(a) * r], c: K.pick([0xffb040, 0xff3020, 0x3080ff, 0xffe0a0]) });
}
K.lamps(bulbs, 0.075, 3);

const star = new THREE.Shape();
for (let i = 0; i < 10; i++) {
  const a = i * Math.PI / 5 + Math.PI / 2, r = i % 2 ? 0.3 : 0.7;
  star[i ? 'lineTo' : 'moveTo'](Math.cos(a) * r, Math.sin(a) * r);
}
const fivePointedStar = K.mesh(new THREE.ExtrudeGeometry(star, { depth: 0.12, bevelEnabled: false }), new THREE.MeshBasicMaterial({ color: new THREE.Color(3, 2.1, 0.7), side: THREE.DoubleSide }), 0, 9.1, 0);