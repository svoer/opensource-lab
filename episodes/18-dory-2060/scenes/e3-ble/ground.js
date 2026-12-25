import * as THREE from 'three';
import * as K from './kit.js';

const ground = new THREE.Mesh(new THREE.PlaneGeometry(120, 120), new THREE.MeshStandardMaterial({ color: 0x4a2f14 }));
ground.rotation.x = -Math.PI / 2;
ground.position.y = 0;
K.scene.add(ground);

const hillColors = [0x7a4a4a, 0x8f5a50, 0xa86a50];
const rows = [
  { x: -60, z: -60, color: 0x7a4a4a },
  { x: -70, z: -80, color: 0x8f5a50 },
  { x: -80, z: -95, color: 0xa86a50 },
];
for (const row of rows) {
  for (let i = 0; i < 4; i++) {
    const hx = row.x + i * 6;
    const hz = row.z;
    const h = new THREE.Mesh(
      new THREE.SphereGeometry(4, 16, 16).scale(26, 2, 8),
      new THREE.MeshStandardMaterial({ color: row.color, roughness: 0.8 })
    );
    h.position.set(hx, 1, hz);
    h.castShadow = h.receiveShadow = true;
    K.scene.add(h);
  }
}
