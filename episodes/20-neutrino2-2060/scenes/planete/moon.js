import * as THREE from 'three';
import * as K from './kit.js';

{
  const geo = new THREE.SphereGeometry(1.3, 48, 32);
  const pos = geo.attributes.position;
  const v = new THREE.Vector3();
  for (let i = 0; i < pos.count; i++) {
    v.set(pos.getX(i), pos.getY(i), pos.getZ(i));
    const n = K.noise2(v.x * 1.5 + 2, v.z * 1.5 + v.y * 0.5) - 0.5;
    v.normalize().multiplyScalar(1.3 + n * 0.12);
    pos.setXYZ(i, v.x, v.y, v.z);
  }
  geo.computeVertexNormals();
  const moon = K.mesh(geo, new THREE.MeshStandardMaterial({ color: 0xb8b0a8, roughness: 1 }), 15, 6, 9);
  moon.castShadow = moon.receiveShadow = true;
}
