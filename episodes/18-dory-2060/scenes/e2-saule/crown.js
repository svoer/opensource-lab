import * as THREE from 'three';
import * as K from './kit.js';

const crown = [];
for (let i = 0; i < 3200; i++) {
  const a = K.rand(0, 6.283), v = Math.acos(K.rand(-0.2, 1)), q = Math.cbrt(K.rand(0.4, 1));
  crown.push({ p: [Math.sin(v) * Math.cos(a) * 5.2 * q, 9.2 + Math.cos(v) * 2.6 * q, Math.sin(v) * Math.sin(a) * 5.2 * q], s: K.rand(0.25, 0.45), c: K.pick([0x64b844, 0x80cc54, 0xa8e064, 0xf0dc70]), w: 0.04 });
}
K.instances(new THREE.BoxGeometry(1, 1, 1), K.windMaterial({ emissive: 0x3a5a14, emissiveIntensity: 0.5 }), crown);

const melt = [];
for (let i = 0; i < 2600; i++) {
  const a = K.rand(0, 6.283), v = Math.acos(K.rand(-0.2, 1)), q = Math.cbrt(K.rand(0.4, 1));
  melt.push({ p: [Math.sin(v) * Math.cos(a) * 3.4 * q, 10.1 + Math.cos(v) * 1.7 * q, Math.sin(v) * Math.sin(a) * 3.4 * q], s: K.rand(0.2, 0.32), c: K.pick([0x5cb040, 0x78c850, 0x94d860]), w: 0.04 });
}
K.instances(new THREE.BoxGeometry(1, 1, 1), K.windMaterial({ emissive: 0x3a5a14, emissiveIntensity: 0.5 }), melt);
