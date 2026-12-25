import * as THREE from 'three';
import * as K from './kit.js';

K.waterfall(new THREE.Vector3(5, 0.3, 7.2), new THREE.Vector3(0.5, 0, 0.8), 2.2, 15);
K.waterfall(new THREE.Vector3(-6.4, 0.3, 5.6), new THREE.Vector3(-0.7, 0, 0.6), 1.8, 14);
K.waterfall(new THREE.Vector3(8.6, 0.3, 0), new THREE.Vector3(1, 0, 0), 1.4, 12);
K.waterfall(new THREE.Vector3(-8.6, 0.3, -1), new THREE.Vector3(-1, 0, 0), 1.4, 12);

const pond = [];
for (let x = 3.5; x <= 4.5; x += 0.2) for (let z = 4.5; z <= 5.5; z += 0.2) {
  pond.push({ p: [x, 0.35, z], s: [1, 1, 1], c: 0x4fc3f7 });
}
K.instances(new THREE.BoxGeometry(0.2, 0.2, 0.2), new THREE.MeshStandardMaterial({ color: 0x4fc3f7, roughness: 0.2 }), pond);

K.particles({ count: 260, box: [22, 5, 16], center: [0, -11, 4], color: 0xcfe6ff, size: 240, fall: 0.2 });