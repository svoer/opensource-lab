import * as THREE from 'three';
import * as K from './kit.js';

const flowers = [];
for (let i = 0; i < 1400; i++) {
  const a = K.rand(0, 6.283), r = 7.6 * Math.sqrt(Math.random()), x = Math.cos(a) * r, z = Math.sin(a) * r;
  flowers.push({ p: [x, Math.round(K.noise2(x * 0.2, z * 0.2) * 3) * 0.5 - 0.15, z], s: [0.22, 0.38, 0.22], c: K.pick([0xff8fc0, 0xffffff, 0xffe070, 0xb090ff]), w: 0.02 });
}
K.instances(new THREE.BoxGeometry(1, 1, 1), K.windMaterial(), flowers);

const blades = [];
for (let i = 0; i < 1600; i++) {
  const a = K.rand(0, 6.283), r = 7.6 * Math.sqrt(Math.random()), x = Math.cos(a) * r, z = Math.sin(a) * r;
  blades.push({ p: [x, Math.round(K.noise2(x * 0.2, z * 0.2) * 3) * 0.5 - 0.15, z], s: [0.05, 0.5, 0.05], c: K.pick([0x5a8a4a, 0x6a9a58, 0x8a9a60]), w: 0.05 });
}
K.instances(new THREE.BoxGeometry(1, 1, 1), K.windMaterial(), blades);