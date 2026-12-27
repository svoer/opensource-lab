import * as THREE from 'three';
import * as K from './kit.js';

{
  const sun = new THREE.DirectionalLight(0xfff0d8, 3.2);
  sun.position.set(-10, 4, 6);
  sun.castShadow = true;
  K.scene.add(sun);

  const amb = new THREE.AmbientLight(0x223044, 0.5);
  K.scene.add(amb);
}

{
  const pts = [];
  for (let i = 0; i < 7000; i++) {
    const v = new THREE.Vector3().randomDirection().multiplyScalar(600);
    pts.push(v.x, v.y, v.z);
  }
  const sg = new THREE.BufferGeometry();
  sg.setAttribute('position', new THREE.Float32BufferAttribute(pts, 3));
  K.scene.add(new THREE.Points(sg, new THREE.PointsMaterial({ color: 0xffffff, size: 1.6, sizeAttenuation: false })));
}
