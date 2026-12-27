import * as THREE from 'three';
import * as K from './kit.js';

{
  K.skyDome(new THREE.Vector3(0.2, 0.03, -1), 0xff7a3c, 0x5a2a5e, 0x0c1030);
}

{
  const pts = [];
  for (let i = 0; i < 900; i++) {
    const v = new THREE.Vector3().randomDirection().multiplyScalar(600);
    if (v.y < 20) continue;
    pts.push(v.x, v.y, v.z);
  }
  const sg = new THREE.BufferGeometry();
  sg.setAttribute('position', new THREE.Float32BufferAttribute(pts, 3));
  K.scene.add(new THREE.Points(sg, new THREE.PointsMaterial({ color: 0xffffff, size: 1.6, sizeAttenuation: false })));
}
