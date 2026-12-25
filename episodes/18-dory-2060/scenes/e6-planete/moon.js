import * as THREE from 'three';
import * as K from './kit.js';

const moon = K.mesh(
  new THREE.SphereGeometry(1.3, 48, 32),
  new THREE.MeshStandardMaterial({ color: 0xb8b0a8, roughness: 1 }),
  15, 6, 9
);
moon.traverse((v) => {
  const nx = K.noise2(v.x * 0.3, v.z * 0.3);
  const nz = K.noise2(v.x * 0.1, v.z * 0.3);
  v.position.x += nx * 0.15;
  v.position.z += nz * 0.15;
});