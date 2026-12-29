import * as THREE from 'three';
import * as K from './kit.js';

const stream = [];
for (let i = 0; i < 60; i++) {
  const x = 2 + i * 0.25;
  const z = -1 + i * 0.15;
  const y = 1.05 + Math.sin(i * 0.3) * 0.05;
  stream.push({ p: [x, y, z], s: [1.3, 0.12, 1.3], c: 0x58c8e0 });
}
K.instances(new THREE.BoxGeometry(1.3, 0.12, 1.3), new THREE.MeshStandardMaterial({ roughness: 0.15, emissive: 0x0a3a4a }), stream);

K.waterfall(new THREE.Vector3(6.5, 1.1, 6), new THREE.Vector3(0.7, 0, 0.714), 1.7, 15);

K.particles({ count: 260, box: [5, 5, 5], center: [8.5, -11, 8], color: 0xe8f8ff, size: 90, fall: 0.4 });
