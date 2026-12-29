import * as THREE from 'three';
import * as K from './kit.js';

// Sky dome at dusk
K.skyDome(new THREE.Vector3(0.2, -0.16, -1), 0xb04a34, 0x3c2360, 0x070b26);

// Sun light
K.sunLight(new THREE.Vector3(6, 14, -30), 0xffb080, 1.2);

// Stars (900 stars, only above y=120)
const pts = [];
for (let i = 0; i < 900; i++) {
  let v = new THREE.Vector3().randomDirection().multiplyScalar(600);
  // Filter stars where y > 120
  if (v.y > 120) {
    pts.push(v.x, v.y, v.z);
  }
}
const sg = new THREE.BufferGeometry();
sg.setAttribute('position', new THREE.Float32BufferAttribute(pts, 3));
K.scene.add(new THREE.Points(sg, new THREE.PointsMaterial({ color: 0xffffff, size: 1.6, sizeAttenuation: false })));